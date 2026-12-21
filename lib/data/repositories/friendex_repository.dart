import 'dart:convert';
import 'dart:typed_data';

import '../../domain/models/friend_group.dart';
import '../../domain/models/moment.dart';
import '../../domain/models/month_recap.dart';
import '../../domain/models/person.dart';
import '../../domain/models/personal_models.dart';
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
    this.groups = const [],
    this.personalPlans = const [],
    this.buyItems = const [],
    this.socialQrs = const [],
    this.utangList = const [],
    required this.mediaCache,
  });

  final List<Person> people;
  final List<Moment> moments;
  final List<FollowUpReminder> followUps;
  final List<FriendGroup> groups;
  final List<PersonalPlan> personalPlans;
  final List<BuyItem> buyItems;
  final List<SocialQrCard> socialQrs;
  final List<UtangEntry> utangList;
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
  static const _groupsKey = 'groups_v1';
  static const _personalPlansKey = 'personal_plans_v1';
  static const _buyItemsKey = 'buy_items_v1';
  static const _socialQrsKey = 'social_qrs_v1';
  static const _utangListKey = 'utang_list_v1';

  final LocalDbService db;
  final PixelatorService pixelator;
  final IcsService ics;
  final ZipBackupService zip;
  final WebIoService webIo;

  Future<FriendexSnapshot> loadOrSeed() async {
    final rawPeople = await db.readStateJson(_peopleKey);
    if (rawPeople == null) {
      const empty = FriendexSnapshot(
        people: [],
        moments: [],
        followUps: [],
        groups: [],
        mediaCache: {},
      );
      await persistAll(
        people: empty.people,
        moments: empty.moments,
        followUps: empty.followUps,
        groups: empty.groups,
      );
      return empty;
    }

    final rawMoments = await db.readStateJson(_momentsKey);
    final rawFollowUps = await db.readStateJson(_followUpsKey);
    final rawGroups = await db.readStateJson(_groupsKey);
    final rawPersonalPlans = await db.readStateJson(_personalPlansKey);
    final rawBuyItems = await db.readStateJson(_buyItemsKey);
    final rawSocialQrs = await db.readStateJson(_socialQrsKey);
    final rawUtangList = await db.readStateJson(_utangListKey);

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
    final groups = rawGroups != null
        ? (jsonDecode(rawGroups) as List<dynamic>)
            .map((e) =>
                FriendGroup.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList()
        : <FriendGroup>[];
    final personalPlans = rawPersonalPlans != null
        ? (jsonDecode(rawPersonalPlans) as List<dynamic>)
            .map((e) =>
                PersonalPlan.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList()
        : <PersonalPlan>[];
    final buyItems = rawBuyItems != null
        ? (jsonDecode(rawBuyItems) as List<dynamic>)
            .map((e) => BuyItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList()
        : <BuyItem>[];
    final socialQrs = rawSocialQrs != null
        ? (jsonDecode(rawSocialQrs) as List<dynamic>)
            .map((e) =>
                SocialQrCard.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList()
        : <SocialQrCard>[];
    final utangList = rawUtangList != null
        ? (jsonDecode(rawUtangList) as List<dynamic>)
            .map((e) =>
                UtangEntry.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList()
        : <UtangEntry>[];
    final media = await db.readAllMedia();

    return FriendexSnapshot(
      people: people,
      moments: moments,
      followUps: followUps,
      groups: groups,
      personalPlans: personalPlans,
      buyItems: buyItems,
      socialQrs: socialQrs,
      utangList: utangList,
      mediaCache: media,
    );
  }

  Future<void> persistAll({
    required List<Person> people,
    required List<Moment> moments,
    required List<FollowUpReminder> followUps,
    List<FriendGroup> groups = const [],
    List<PersonalPlan> personalPlans = const [],
    List<BuyItem> buyItems = const [],
    List<SocialQrCard> socialQrs = const [],
    List<UtangEntry> utangList = const [],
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
    await db.writeStateJson(
      _groupsKey,
      jsonEncode(groups.map((g) => g.toJson()).toList()),
    );
    await db.writeStateJson(
      _personalPlansKey,
      jsonEncode(personalPlans.map((p) => p.toJson()).toList()),
    );
    await db.writeStateJson(
      _buyItemsKey,
      jsonEncode(buyItems.map((b) => b.toJson()).toList()),
    );
    await db.writeStateJson(
      _socialQrsKey,
      jsonEncode(socialQrs.map((q) => q.toJson()).toList()),
    );
    await db.writeStateJson(
      _utangListKey,
      jsonEncode(utangList.map((u) => u.toJson()).toList()),
    );
  }

  Future<String> saveCompressedPhoto(Uint8List rawBytes) async {
    final compressed = pixelator.compressMomentPhoto(rawBytes) ?? rawBytes;
    final id = 'photo_${DateTime.now().microsecondsSinceEpoch}.jpg';
    await db.saveMediaBytes(id, compressed);
    return id;
  }

  /// Saves a person's uploaded/taken photo as-is (square-cropped, no pixelation).
  Future<({String id, Uint8List bytes})> saveRawAvatarPhoto(
    Uint8List rawBytes,
  ) async {
    final prepared = pixelator.prepareRawSquareAvatar(rawBytes) ?? rawBytes;
    final id = 'avatar_${DateTime.now().microsecondsSinceEpoch}.jpg';
    await db.saveMediaBytes(id, prepared);
    return (id: id, bytes: prepared);
  }

  /// Saves a social QR image losslessly so phone cameras can scan it crisply.
  Future<({String id, Uint8List bytes})> saveRawQrImage(
    Uint8List rawBytes,
  ) async {
    final id = 'qr_${DateTime.now().microsecondsSinceEpoch}.png';
    await db.saveMediaBytes(id, rawBytes);
    return (id: id, bytes: rawBytes);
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
        groups: snapshot.groups,
        personalPlans: snapshot.personalPlans,
        buyItems: snapshot.buyItems,
        socialQrs: snapshot.socialQrs,
        utangList: snapshot.utangList,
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
      groups: bundle.groups,
      personalPlans: bundle.personalPlans,
      buyItems: bundle.buyItems,
      socialQrs: bundle.socialQrs,
      utangList: bundle.utangList,
    );
    return FriendexSnapshot(
      people: bundle.people,
      moments: bundle.moments,
      followUps: bundle.followUps,
      groups: bundle.groups,
      personalPlans: bundle.personalPlans,
      buyItems: bundle.buyItems,
      socialQrs: bundle.socialQrs,
      utangList: bundle.utangList,
      mediaCache: bundle.media,
    );
  }

  Future<void> exportCustomCalendarIcs({
    required String uid,
    required String title,
    required String description,
    required DateTime eventDateTime,
    required DateTime reminderDateTime,
    bool repeatYearly = false,
  }) async {
    final content = ics.buildCustomTimedEvent(
      uid: uid,
      title: title,
      description: description,
      eventDateTime: eventDateTime,
      reminderDateTime: reminderDateTime,
      repeatYearly: repeatYearly,
    );
    final slug = title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    await webIo.downloadTextFile(
      content: content,
      fileName: 'friendex-$slug.ics',
      mimeType: 'text/calendar;charset=utf-8',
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

  Future<void> exportPlanIcs(
    FollowUpReminder plan, {
    Person? person,
    FriendGroup? group,
  }) async {
    final content = ics.buildPlanEvent(plan, person: person, group: group);
    await webIo.downloadTextFile(
      content: content,
      fileName: 'friendex-plan-${plan.id}.ics',
      mimeType: 'text/calendar;charset=utf-8',
    );
  }
}
