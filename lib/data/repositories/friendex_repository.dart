import 'dart:convert';
import 'dart:typed_data';

import '../../domain/models/moment.dart';
import '../../domain/models/month_recap.dart';
import '../../domain/models/person.dart';
import '../services/ics_service.dart';
import '../services/local_db_service.dart';
import '../services/pixelator_service.dart';
import '../services/web_io_service.dart';
import '../services/zip_backup_service.dart';

class FriendexSnapshot {
  const FriendexSnapshot({
    required this.people,
    required this.moments,
    required this.followUps,
    required this.mediaCache,
  });

  final List<Person> people;
  final List<Moment> moments;
  final List<FollowUpReminder> followUps;
  final Map<String, Uint8List> mediaCache;
}

class FriendexRepository {
  FriendexRepository({
    LocalDbService? db,
    PixelatorService? pixelator,
    IcsService? ics,
    ZipBackupService? zip,
    WebIoService? webIo,
  })  : db = db ?? LocalDbService(),
        pixelator = pixelator ?? PixelatorService(),
        ics = ics ?? IcsService(),
        zip = zip ?? ZipBackupService(),
        webIo = webIo ?? WebIoService();

  static const _peopleKey = 'people_v1';
  static const _momentsKey = 'moments_v1';
  static const _followUpsKey = 'follow_ups_v1';

  final LocalDbService db;
  final PixelatorService pixelator;
  final IcsService ics;
  final ZipBackupService zip;
  final WebIoService webIo;

  Future<FriendexSnapshot> loadOrSeed() async {
    final rawPeople = await db.readStateJson(_peopleKey);
    if (rawPeople == null) {
      final seeded = _buildInitialSeed();
      await persistAll(
        people: seeded.people,
        moments: seeded.moments,
        followUps: seeded.followUps,
      );
      return seeded;
    }

    final rawMoments = await db.readStateJson(_momentsKey);
    final rawFollowUps = await db.readStateJson(_followUpsKey);

    final people = (jsonDecode(rawPeople) as List<dynamic>)
        .map((e) => Person.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final moments = rawMoments != null
        ? (jsonDecode(rawMoments) as List<dynamic>)
            .map((e) => Moment.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList()
        : <Moment>[];
    final followUps = rawFollowUps != null
        ? (jsonDecode(rawFollowUps) as List<dynamic>)
            .map((e) =>
                FollowUpReminder.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList()
        : <FollowUpReminder>[];
    final media = await db.readAllMedia();

    return FriendexSnapshot(
      people: people,
      moments: moments,
      followUps: followUps,
      mediaCache: media,
    );
  }

  Future<void> persistAll({
    required List<Person> people,
    required List<Moment> moments,
    required List<FollowUpReminder> followUps,
  }) async {
    await db.writeStateJson(
      _peopleKey,
      jsonEncode(people.map((p) => p.toJson()).toList()),
    );
    await db.writeStateJson(
      _momentsKey,
      jsonEncode(moments.map((m) => m.toJson()).toList()),
    );
    await db.writeStateJson(
      _followUpsKey,
      jsonEncode(followUps.map((f) => f.toJson()).toList()),
    );
  }

  Future<String> saveCompressedPhoto(Uint8List rawBytes) async {
    final compressed = pixelator.compressMomentPhoto(rawBytes) ?? rawBytes;
    final id = 'photo_${DateTime.now().microsecondsSinceEpoch}.jpg';
    await db.saveMediaBytes(id, compressed);
    return id;
  }

  Future<({String id, Uint8List bytes})?> savePixelatedAvatar(
    Uint8List rawBytes, {
    int gridSize = 16,
    PixelPalettePreset preset = PixelPalettePreset.pokedexWarm,
  }) async {
    final pix = pixelator.pixelatePhoto(
      rawBytes,
      gridSize: gridSize,
      preset: preset,
    );
    if (pix == null) return null;
    final id = 'avatar_${DateTime.now().microsecondsSinceEpoch}.png';
    await db.saveMediaBytes(id, pix);
    return (id: id, bytes: pix);
  }

  /// Total in-person meetups logged for a person.
  int meetupCountFor(String personId, List<Moment> moments) {
    return moments
        .where((m) => m.isInPerson && m.personIds.contains(personId))
        .length;
  }

  /// Active consecutive-day in-person streak (counts up to today or yesterday).
  int currentStreakFor(
    String personId,
    List<Moment> moments, [
    DateTime? nowOverride,
  ]) {
    final days = moments
        .where((m) => m.isInPerson && m.personIds.contains(personId))
        .map((m) => m.calendarDay)
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    if (days.isEmpty) return 0;
    final now = nowOverride ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    // Active streak must include today or yesterday
    if (days.first != today && days.first != yesterday) return 0;

    int streak = 1;
    for (int i = 1; i < days.length; i++) {
      final expected = days[i - 1].subtract(const Duration(days: 1));
      if (days[i] == expected) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  /// Longest consecutive-day streak in a given set of moments.
  int longestStreakFor(String personId, List<Moment> moments) {
    final days = moments
        .where((m) => m.isInPerson && m.personIds.contains(personId))
        .map((m) => m.calendarDay)
        .toSet()
        .toList()
      ..sort();
    if (days.isEmpty) return 0;
    int best = 1;
    int cur = 1;
    for (int i = 1; i < days.length; i++) {
      if (days[i].difference(days[i - 1]).inDays == 1) {
        cur++;
        if (cur > best) best = cur;
      } else {
        cur = 1;
      }
    }
    return best;
  }

  MonthRecap buildMonthRecap({
    required int year,
    required int month,
    required List<Person> people,
    required List<Moment> moments,
  }) {
    final personById = {for (final p in people) p.id: p};
    final monthMoments = moments
        .where((m) => m.timestamp.year == year && m.timestamp.month == month)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    final inPersonMoments = monthMoments.where((m) => m.isInPerson).toList();
    final totalNotes = monthMoments.where((m) => !m.isInPerson).length;

    // Count meetups per person
    final counts = <String, int>{};
    for (final m in inPersonMoments) {
      for (final pid in m.personIds) {
        counts[pid] = (counts[pid] ?? 0) + 1;
      }
    }

    final leaderboard = <CompanionRank>[];
    for (final entry in counts.entries) {
      final p = personById[entry.key];
      if (p != null) {
        leaderboard.add(
          CompanionRank(
            person: p,
            meetupCount: entry.value,
            streakDays: longestStreakFor(p.id, monthMoments),
          ),
        );
      }
    }
    leaderboard.sort((a, b) => b.meetupCount.compareTo(a.meetupCount));

    Person? bestStreakPerson;
    int bestStreakDays = 0;
    for (final p in people) {
      final st = longestStreakFor(p.id, monthMoments);
      if (st > bestStreakDays) {
        bestStreakDays = st;
        bestStreakPerson = p;
      }
    }

    final newPeople = people
        .where((p) => p.createdAt.year == year && p.createdAt.month == month)
        .toList();

    final photos = <RecapPhotoItem>[];
    const monthNames = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
    ];
    for (final m in monthMoments) {
      final who = m.personIds
          .map((id) => personById[id]?.name.split(' ').first.toUpperCase() ?? 'FRIEND')
          .take(2)
          .join(' & ');
      final dateStr =
          '${monthNames[m.timestamp.month - 1]} ${m.timestamp.day.toString().padLeft(2, '0')}';
      final title = m.location.isNotEmpty
          ? m.location
          : (m.note.length > 18 ? '${m.note.substring(0, 18)}...' : m.note);

      for (final pid in m.photoIds) {
        photos.add(
          RecapPhotoItem(
            title: title.isEmpty ? 'Memory Snapshot' : title,
            dateLabel: dateStr,
            personLabel: who,
            photoId: pid,
          ),
        );
      }
      if (m.photoIds.isEmpty && m.samplePhotoKey != null) {
        photos.add(
          RecapPhotoItem(
            title: title.isEmpty ? 'Memory Snapshot' : title,
            dateLabel: dateStr,
            personLabel: who,
            samplePhotoKey: m.samplePhotoKey,
          ),
        );
      }
    }

    return MonthRecap(
      year: year,
      month: month,
      totalMeetups: inPersonMoments.length,
      totalNotes: totalNotes,
      photoCount: photos.length,
      bestStreakDays: bestStreakDays,
      bestStreakPerson: bestStreakPerson,
      mostSeenPerson: leaderboard.isNotEmpty ? leaderboard.first.person : null,
      mostSeenCount: leaderboard.isNotEmpty ? leaderboard.first.meetupCount : 0,
      newPeople: newPeople,
      photos: photos,
      leaderboard: leaderboard,
      highlights: monthMoments.where((m) => m.note.isNotEmpty).take(5).toList(),
    );
  }

  Future<void> exportZipBackup(FriendexSnapshot snapshot) async {
    final bytes = zip.encodeZip(
      FriendexBackupBundle(
        people: snapshot.people,
        moments: snapshot.moments,
        followUps: snapshot.followUps,
        media: snapshot.mediaCache,
      ),
    );
    final now = DateTime.now();
    final stamp =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    await webIo.downloadBinaryFile(
      bytes: bytes,
      fileName: 'friendex-backup-$stamp.zip',
      mimeType: 'application/zip',
    );
  }

  Future<FriendexSnapshot?> importZipBackup() async {
    final zipBytes = await webIo.pickZipBytes();
    if (zipBytes == null) return null;
    final bundle = zip.decodeZip(zipBytes);

    await db.clearAllMedia();
    for (final entry in bundle.media.entries) {
      await db.saveMediaBytes(entry.key, entry.value);
    }
    await persistAll(
      people: bundle.people,
      moments: bundle.moments,
      followUps: bundle.followUps,
    );
    return FriendexSnapshot(
      people: bundle.people,
      moments: bundle.moments,
      followUps: bundle.followUps,
      mediaCache: bundle.media,
    );
  }

  Future<void> exportBirthdayIcs(Person person) async {
    final content = ics.buildBirthdayEvent(person);
    if (content.isEmpty) return;
    final slug = person.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    await webIo.downloadTextFile(
      content: content,
      fileName: 'friendex-birthday-$slug.ics',
      mimeType: 'text/calendar;charset=utf-8',
    );
  }

  Future<void> exportFollowUpIcs(FollowUpReminder reminder, Person? person) async {
    final content = ics.buildFollowUpEvent(reminder, person);
    await webIo.downloadTextFile(
      content: content,
      fileName: 'friendex-followup-${reminder.id}.ics',
      mimeType: 'text/calendar;charset=utf-8',
    );
  }

  FriendexSnapshot _buildInitialSeed() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 16, 20);
    final mayaBday = DateTime(now.year - 26, now.month, now.day)
        .add(const Duration(days: 2));

    final maya = Person(
      id: 'p_maya',
      dexNumber: 1,
      name: 'Maya Lin',
      isFavorite: true,
      types: const ['Close Friend', 'Coffee'],
      birthday: mayaBday,
      favoriteCake: 'Matcha Mille Crepe',
      strength: 'Always remembers tiny details and calms any tense room.',
      weakness: 'Chronically 10 mins late whenever iced matcha is involved.',
      signatureMove:
          'Surprise Polaroid Snapshot — captures the best candid moment.',
      likes: const ['Iced Matcha', 'Pottery', 'Ghibli Films', 'Rainy Walks'],
      dislikes: const ['Crowded Malls', 'Cilantro', 'Loud Alarms'],
      bio:
          'Met at the indie design meetup in 2023—bonded over iced matcha and late-night pixel art sketches.',
      rpgStats: const [
        RpgStat(name: 'HUMOR', value: 92, toneKey: 'cobalt'),
        RpgStat(name: 'RELIABILITY', value: 88, toneKey: 'emerald'),
        RpgStat(name: 'ENERGY', value: 76, toneKey: 'amber'),
        RpgStat(name: 'WARMTH', value: 95, toneKey: 'crimson'),
        RpgStat(name: 'CRAFT', value: 84, toneKey: 'plum'),
      ],
      presetSpriteKey: 'maya',
      avatarFrameTone: 'emerald',
      createdAt: today.subtract(const Duration(days: 40)),
    );

    final kenji = Person(
      id: 'p_kenji',
      dexNumber: 2,
      name: 'Kenji Sato',
      isFavorite: true,
      types: const ['Work', 'College'],
      birthday: DateTime(now.year - 27, 4, 19),
      favoriteCake: 'Basque Burnt Cheesecake',
      strength: 'Debugs life and code with total calm at 2 AM.',
      weakness: 'Cannot say no to a new mechanical keyboard group buy.',
      signatureMove: 'Late-Night Ramen Rescue — always knows an open counter.',
      likes: const ['Spicy Miso Ramen', 'Synthwave', 'Keyboards', 'Cycling'],
      dislikes: const ['Early 7AM Calls', 'Soggy Fries'],
      bio:
          'College lab partner turned weekend ramen buddy—always down for a spontaneous build sprint.',
      rpgStats: const [
        RpgStat(name: 'HUMOR', value: 84, toneKey: 'cobalt'),
        RpgStat(name: 'RELIABILITY', value: 94, toneKey: 'emerald'),
        RpgStat(name: 'ENERGY', value: 72, toneKey: 'amber'),
        RpgStat(name: 'WARMTH', value: 82, toneKey: 'crimson'),
        RpgStat(name: 'CRAFT', value: 96, toneKey: 'plum'),
      ],
      presetSpriteKey: 'kenji',
      avatarFrameTone: 'cobalt',
      createdAt: today.subtract(const Duration(days: 12)),
    );

    final sora = Person(
      id: 'p_sora',
      dexNumber: 3,
      name: 'Sora Tanaka',
      isFavorite: true,
      types: const ['Family'],
      birthday: DateTime(now.year - 24, 8, 7),
      favoriteCake: 'Strawberry Shortcake',
      strength: 'Turns ordinary Sundays into warm family rituals.',
      weakness: 'Buys three mystery novels before finishing the first.',
      signatureMove: 'Care Package Drop — shows up with baked goods unannounced.',
      likes: const ['Oat Milk Lattes', 'Cozy Mysteries', 'Sunset Parks'],
      dislikes: const ['Cold Coffee', 'Horror Movies'],
      bio:
          'Cousin and co-conspirator at every family dinner; best book recommendations in the city.',
      rpgStats: const [
        RpgStat(name: 'HUMOR', value: 88, toneKey: 'cobalt'),
        RpgStat(name: 'RELIABILITY', value: 90, toneKey: 'emerald'),
        RpgStat(name: 'ENERGY', value: 82, toneKey: 'amber'),
        RpgStat(name: 'WARMTH', value: 96, toneKey: 'crimson'),
        RpgStat(name: 'CRAFT', value: 79, toneKey: 'plum'),
      ],
      presetSpriteKey: 'sora',
      avatarFrameTone: 'amber',
      createdAt: today.subtract(const Duration(days: 6)),
    );

    final leo = Person(
      id: 'p_leo',
      dexNumber: 4,
      name: 'Leo Cruz',
      isFavorite: false,
      types: const ['College'],
      birthday: DateTime(now.year - 26, 11, 28),
      favoriteCake: 'Mango Bravo',
      strength: 'Instant icebreaker—makes strangers feel like old friends.',
      weakness: 'Always forgets his umbrella during typhoon season.',
      signatureMove: 'Acoustic Jam Encore — pulls out a guitar anywhere.',
      likes: const ['Indie Rock', 'Street Tacos', 'Basketball'],
      dislikes: const ['Traffic Jams', 'Bitter Melon'],
      bio:
          'Bandmate from freshman year—still grabs late-night noodles after every rehearsal.',
      rpgStats: const [
        RpgStat(name: 'HUMOR', value: 95, toneKey: 'cobalt'),
        RpgStat(name: 'RELIABILITY', value: 78, toneKey: 'emerald'),
        RpgStat(name: 'ENERGY', value: 93, toneKey: 'amber'),
        RpgStat(name: 'WARMTH', value: 89, toneKey: 'crimson'),
        RpgStat(name: 'CRAFT', value: 81, toneKey: 'plum'),
      ],
      presetSpriteKey: 'leo',
      avatarFrameTone: 'plum',
      createdAt: today.subtract(const Duration(days: 3)),
    );

    // Seed moments giving Maya a real 5-day active streak, Kenji 3-day, Sora 2-day,
    // and 4 distinct sample pixel photo scenes for Month Recap!
    final moments = <Moment>[
      Moment(
        id: 'm_1',
        personIds: const ['p_maya'],
        timestamp: today,
        isInPerson: true,
        location: 'Kissa Coffee',
        note:
            'Celebrated her studio keys over iced matcha. Wants to try pottery next month.',
        samplePhotoKey: 'matcha',
      ),
      Moment(
        id: 'm_2',
        personIds: const ['p_kenji', 'p_leo'],
        timestamp: today.subtract(const Duration(days: 1, hours: -5)),
        isInPerson: true,
        location: 'Ichiran Alley',
        note:
            'Late-night ramen after rehearsal. Kenji prefers extra spicy miso broth.',
        samplePhotoKey: 'ramen',
      ),
      Moment(
        id: 'm_3',
        personIds: const ['p_maya'],
        timestamp: today.subtract(const Duration(days: 1, hours: 2)),
        isInPerson: true,
        location: 'Bookshop Corner',
        note: 'Quick zine browse and picked up pixel art reference books.',
      ),
      Moment(
        id: 'm_4',
        personIds: const ['p_maya', 'p_kenji'],
        timestamp: today.subtract(const Duration(days: 2, hours: 1)),
        isInPerson: true,
        location: 'Co-work Loft',
        note: 'Reviewed Kenji’s prototype demo slides and grabbed pour-over.',
      ),
      Moment(
        id: 'm_5',
        personIds: const ['p_sora'],
        timestamp: today.subtract(const Duration(days: 2, hours: 4)),
        isInPerson: false,
        note:
            'Mentioned she switched to oat milk lattes and loves cozy mystery novels.',
      ),
      Moment(
        id: 'm_6',
        personIds: const ['p_maya', 'p_sora'],
        timestamp: today.subtract(const Duration(days: 3)),
        isInPerson: true,
        location: 'Sunset Park',
        note: 'Golden hour walk around the park pond with iced oat lattes.',
        samplePhotoKey: 'park',
      ),
      Moment(
        id: 'm_7',
        personIds: const ['p_kenji', 'p_sora'],
        timestamp: today.subtract(const Duration(days: 3, hours: 3)),
        isInPerson: true,
        location: 'Corner Bakery',
        note: 'Picked up pastries for the weekend family dinner.',
      ),
      Moment(
        id: 'm_8',
        personIds: const ['p_maya', 'p_sora', 'p_leo'],
        timestamp: today.subtract(const Duration(days: 4)),
        isInPerson: true,
        location: 'Cake Night',
        note: 'Tested homemade matcha crepe slices before Maya’s birthday week.',
        samplePhotoKey: 'cake',
      ),
    ];

    final followUps = <FollowUpReminder>[
      FollowUpReminder(
        id: 'f_1',
        personId: 'p_kenji',
        title: 'Ask Kenji about demo day',
        dueDate: DateTime(now.year, now.month, now.day).add(const Duration(days: 1)),
      ),
    ];

    return FriendexSnapshot(
      people: [maya, kenji, sora, leo],
      moments: moments,
      followUps: followUps,
      mediaCache: const {},
    );
  }
}
