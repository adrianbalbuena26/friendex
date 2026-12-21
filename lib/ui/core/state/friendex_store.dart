import 'dart:typed_data';
import 'package:flutter/widgets.dart';

import '../../../data/repositories/friendex_repository.dart';
import '../../../data/services/pixelator_service.dart';
import '../../../domain/models/friend_group.dart';
import '../../../domain/models/moment.dart';
import '../../../domain/models/month_recap.dart';
import '../../../domain/models/person.dart';

class FriendexStore extends ChangeNotifier {
  FriendexStore({FriendexRepository? repository})
      : _repo = repository ?? FriendexRepository();

  final FriendexRepository _repo;

  bool _isReady = false;
  bool get isReady => _isReady;

  List<Person> _people = const [];
  List<Person> get people => List.unmodifiable(_people);

  List<Moment> _moments = const [];
  List<Moment> get moments => List.unmodifiable(_moments);

  List<FollowUpReminder> _plans = const [];
  List<FollowUpReminder> get plans => List.unmodifiable(_plans);
  List<FollowUpReminder> get followUps => plans;

  List<FriendGroup> _groups = const [];
  List<FriendGroup> get groups => List.unmodifiable(_groups);

  Map<String, Uint8List> _media = const {};
  Uint8List? mediaBytesFor(String? id) => id == null ? null : _media[id];

  String _quietStatus = 'ON-DEVICE ONLY  •  SAVED';
  String get quietStatus => _quietStatus;

  Future<void> initialize() async {
    final snap = await _repo.loadOrSeed();
    _people = snap.people;
    _moments = snap.moments;
    _plans = snap.followUps;
    _groups = snap.groups;
    _media = Map<String, Uint8List>.from(snap.mediaCache);
    _isReady = true;
    notifyListeners();
  }

  Person? personById(String? id) {
    if (id == null) return null;
    for (final p in _people) {
      if (p.id == id) return p;
    }
    return null;
  }

  FriendGroup? groupById(String? id) {
    if (id == null) return null;
    for (final g in _groups) {
      if (g.id == id) return g;
    }
    return null;
  }

  List<FriendGroup> groupsForPerson(String personId) =>
      _groups.where((g) => g.memberIds.contains(personId)).toList();

  List<Moment> momentsForGroup(String groupId) =>
      _moments.where((m) => m.groupId == groupId).toList();

  List<FollowUpReminder> plansForGroup(String groupId) {
    final list = _plans.where((p) => p.groupId == groupId).toList();
    list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list;
  }

  List<FollowUpReminder> plansForPerson(String personId) {
    final list = _plans.where((p) => p.personId == personId).toList();
    list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list;
  }

  int meetupCount(String personId) => _repo.meetupCountFor(personId, _moments);

  int currentStreak(String personId) =>
      _repo.currentStreakFor(personId, _moments);

  int get totalMeetups => _moments.where((m) => m.isInPerson).length;

  int get topActiveStreak {
    int best = 0;
    for (final p in _people) {
      final s = currentStreak(p.id);
      if (s > best) best = s;
    }
    return best;
  }

  int get friendsSeenThisWeek {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    final ids = <String>{};
    for (final m in _moments) {
      if (m.isInPerson && m.timestamp.isAfter(cutoff)) {
        ids.addAll(m.personIds);
      }
    }
    return ids.length;
  }

  List<Person> get favorites {
    final favs = _people.where((p) => p.isFavorite).toList();
    if (favs.isNotEmpty) return favs;
    return _people.take(3).toList();
  }

  List<Person> upcomingBirthdays({int withinDays = 45}) {
    final list = _people.where((p) {
      final d = p.daysUntilBirthday();
      if (d == null || d > withinDays) return false;
      final nextYear = p.nextBirthdayYear();
      if (nextYear != null && p.lastCelebratedBirthdayYear == nextYear) {
        return false;
      }
      return true;
    }).toList();
    list.sort(
      (a, b) => (a.daysUntilBirthday() ?? 999)
          .compareTo(b.daysUntilBirthday() ?? 999),
    );
    return list;
  }

  Future<void> markBirthdayDone(String personId) async {
    final target = personById(personId);
    if (target == null) return;
    final nextYear = target.nextBirthdayYear();
    if (nextYear == null) return;
    _people = _people
        .map((p) => p.id == personId
            ? p.copyWith(lastCelebratedBirthdayYear: nextYear)
            : p)
        .toList();
    await _persist('BIRTHDAY MARKED DONE');
  }

  List<FollowUpReminder> get pendingPlans {
    final list = _plans.where((f) => !f.isDone).toList();
    list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list;
  }

  MonthRecap recapFor(int year, int month) => _repo.buildMonthRecap(
        year: year,
        month: month,
        people: _people,
        moments: _moments,
      );

  /// Finds best ghost-completion match for quick-capture typing.
  Person? matchGhostPerson(String query, Set<String> excludedIds) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return null;
    for (final p in _people) {
      if (excludedIds.contains(p.id)) continue;
      if (p.name.toLowerCase().startsWith(q)) return p;
    }
    return null;
  }

  Future<Person> createPerson({
    required String name,
    List<String> types = const [],
    DateTime? birthday,
    int? manualAge,
    String favoriteCake = '',
    String strength = '',
    String weakness = '',
    String signatureMove = '',
    List<String> likes = const [],
    List<String> dislikes = const [],
    String bio = '',
    bool isFavorite = false,
    bool isStub = false,
    Uint8List? rawPhotoBytes,
    PixelPalettePreset palettePreset = PixelPalettePreset.pokedexWarm,
    int pixelGridSize = 16,
  }) async {
    final nextDex = _people.isEmpty
        ? 1
        : (_people.map((p) => p.dexNumber).reduce((a, b) => a > b ? a : b) + 1);
    const tones = ['emerald', 'cobalt', 'amber', 'plum', 'crimson'];
    String? avatarId;
    if (rawPhotoBytes != null) {
      final saved = await _repo.savePixelatedAvatar(
        rawPhotoBytes,
        gridSize: pixelGridSize,
        preset: palettePreset,
      );
      if (saved != null) {
        avatarId = saved.id;
        _media = {..._media, saved.id: saved.bytes};
      }
    }

    final person = Person(
      id: 'p_${DateTime.now().microsecondsSinceEpoch}',
      dexNumber: nextDex,
      name: name.trim(),
      isFavorite: isFavorite,
      types: types,
      birthday: birthday,
      manualAge: manualAge,
      favoriteCake: favoriteCake.trim(),
      strength: strength.trim(),
      weakness: weakness.trim(),
      signatureMove: signatureMove.trim(),
      likes: likes,
      dislikes: dislikes,
      bio: bio.trim(),
      rpgStats: Person.defaultStats(),
      pixelAvatarId: avatarId,
      avatarFrameTone: tones[(nextDex - 1) % tones.length],
      createdAt: DateTime.now(),
      isStub: isStub,
    );

    _people = [..._people, person];
    await _persist('SAVED ${person.formattedDexNumber} TO PHONE');
    return person;
  }

  Future<void> updatePerson(Person updated) async {
    _people = _people
        .map((p) => p.id == updated.id ? updated.copyWith(isStub: false) : p)
        .toList();
    await _persist('UPDATED ${updated.name.toUpperCase()}');
  }

  Future<void> toggleFavorite(String personId) async {
    final target = personById(personId);
    if (target == null) return;
    await updatePerson(target.copyWith(isFavorite: !target.isFavorite));
  }

  // --- Friend Circles / Groups ---

  Future<FriendGroup> createGroup({
    required String name,
    required List<String> memberIds,
    String toneKey = 'emerald',
  }) async {
    final group = FriendGroup(
      id: 'g_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      memberIds: List<String>.from(memberIds.toSet()),
      toneKey: toneKey,
      createdAt: DateTime.now(),
    );
    _groups = [..._groups, group];
    await _persist('CREATED GROUP: ${group.name.toUpperCase()}');
    return group;
  }

  Future<void> updateGroup(FriendGroup updated) async {
    _groups = _groups
        .map((g) => g.id == updated.id
            ? updated.copyWith(
                name: updated.name.trim(),
                memberIds: List<String>.from(updated.memberIds.toSet()),
              )
            : g)
        .toList();
    await _persist('UPDATED GROUP: ${updated.name.toUpperCase()}');
  }

  Future<void> deleteGroup(String groupId) async {
    _groups = _groups.where((g) => g.id != groupId).toList();
    // Remove plans tied exclusively to this group, while keeping memories intact
    _plans = _plans.where((p) => p.groupId != groupId).toList();
    _moments = _moments
        .map((m) => m.groupId == groupId ? m.copyWith(clearGroupId: true) : m)
        .toList();
    await _persist('GROUP DELETED');
  }

  Future<void> pixelateAndSaveAvatar({
    required String personId,
    required Uint8List rawImageBytes,
    int gridSize = 16,
    PixelPalettePreset preset = PixelPalettePreset.pokedexWarm,
  }) async {
    final target = personById(personId);
    if (target == null) return;
    final saved = await _repo.savePixelatedAvatar(
      rawImageBytes,
      gridSize: gridSize,
      preset: preset,
    );
    if (saved == null) return;
    _media = {..._media, saved.id: saved.bytes};
    await updatePerson(target.copyWith(pixelAvatarId: saved.id));
  }

  Future<Uint8List?> pickImageFromDevice() => _repo.webIo.pickImageBytes();

  Uint8List? previewPixelation(
    Uint8List rawBytes, {
    int gridSize = 16,
    PixelPalettePreset preset = PixelPalettePreset.pokedexWarm,
  }) {
    return _repo.pixelator.pixelatePhoto(
      rawBytes,
      gridSize: gridSize,
      preset: preset,
    );
  }

  /// Saves a moment (for people and/or a friend group), compresses up to 4 photos,
  /// optionally attaches a plan, and persists locally to IndexedDB.
  Future<Moment> saveMoment({
    required List<String> existingPersonIds,
    required List<String> newStubNames,
    String? groupId,
    required bool isInPerson,
    required String note,
    required String location,
    required List<Uint8List> attachedPhotoBytes,
    DateTime? planDate,
    String? planTitle,
  }) async {
    final resolvedIds = List<String>.from(existingPersonIds);

    final group = groupById(groupId);
    if (group != null && resolvedIds.isEmpty) {
      resolvedIds.addAll(group.memberIds);
    }

    for (final rawName in newStubNames) {
      final clean = rawName.trim();
      if (clean.isEmpty) continue;
      final existing = _people.where(
        (p) => p.name.toLowerCase() == clean.toLowerCase(),
      );
      if (existing.isNotEmpty) {
        if (!resolvedIds.contains(existing.first.id)) {
          resolvedIds.add(existing.first.id);
        }
      } else {
        final stub = await createPerson(name: clean, isStub: true);
        resolvedIds.add(stub.id);
      }
    }

    final photoIds = <String>[];
    for (final bytes in attachedPhotoBytes.take(4)) {
      final id = await _repo.saveCompressedPhoto(bytes);
      final stored = await _repo.db.readMediaBytes(id);
      if (stored != null) {
        _media = {..._media, id: stored};
      }
      photoIds.add(id);
    }

    String? createdPlanId;
    if (planDate != null && (group != null || resolvedIds.isNotEmpty)) {
      final defaultTitle = group != null
          ? 'Plan with ${group.name}'
          : 'Plan with ${personById(resolvedIds.first)?.name ?? "friend"}';
      final plan = FollowUpReminder(
        id: 'f_${DateTime.now().microsecondsSinceEpoch}',
        personId: group == null && resolvedIds.isNotEmpty
            ? resolvedIds.first
            : null,
        groupId: group?.id,
        title: (planTitle != null && planTitle.trim().isNotEmpty)
            ? planTitle.trim()
            : defaultTitle,
        dueDate: planDate,
      );
      _plans = [..._plans, plan];
      createdPlanId = plan.id;
    }

    final moment = Moment(
      id: 'm_${DateTime.now().microsecondsSinceEpoch}',
      personIds: resolvedIds,
      groupId: group?.id,
      timestamp: DateTime.now(),
      isInPerson: isInPerson,
      note: note.trim(),
      location: location.trim(),
      photoIds: photoIds,
      followUpId: createdPlanId,
    );

    _moments = [moment, ..._moments];
    await _persist('SAVED TO FRIENDEX & TIMELINE');
    return moment;
  }

  Future<void> addPlan({
    String? personId,
    String? groupId,
    required String title,
    required DateTime dueDate,
  }) async {
    final plan = FollowUpReminder(
      id: 'f_${DateTime.now().microsecondsSinceEpoch}',
      personId: personId,
      groupId: groupId,
      title: title.trim(),
      dueDate: dueDate,
    );
    _plans = [..._plans, plan];
    await _persist('PLAN SAVED LOCALLY');
  }

  Future<void> togglePlanDone(String planId) async {
    _plans = _plans
        .map((f) => f.id == planId ? f.copyWith(isDone: !f.isDone) : f)
        .toList();
    await _persist('PLAN UPDATED');
  }

  Future<void> deletePlan(String planId) async {
    _plans = _plans.where((f) => f.id != planId).toList();
    await _persist('PLAN DELETED');
  }

  Future<void> exportBirthdayIcs(Person person) async {
    await _repo.exportBirthdayIcs(person);
    _setStatus('EXPORTED BIRTHDAY .ICS');
  }

  Future<void> exportPlanIcs(FollowUpReminder plan) async {
    await _repo.exportPlanIcs(
      plan,
      person: personById(plan.personId),
      group: groupById(plan.groupId),
    );
    _setStatus('EXPORTED PLAN .ICS');
  }

  Future<void> exportZipBackup() async {
    await _repo.exportZipBackup(
      FriendexSnapshot(
        people: _people,
        moments: _moments,
        followUps: _plans,
        groups: _groups,
        mediaCache: _media,
      ),
    );
    _setStatus('EXPORTED LOCAL .ZIP BACKUP');
  }

  Future<bool> importZipBackup() async {
    final restored = await _repo.importZipBackup();
    if (restored == null) return false;
    _people = restored.people;
    _moments = restored.moments;
    _plans = restored.followUps;
    _groups = restored.groups;
    _media = Map<String, Uint8List>.from(restored.mediaCache);
    _setStatus('RESTORED ${_people.length} ENTRIES FROM .ZIP');
    return true;
  }

  Future<void> _persist(String statusMessage) async {
    await _repo.persistAll(
      people: _people,
      moments: _moments,
      followUps: _plans,
      groups: _groups,
    );
    _setStatus(statusMessage);
  }

  void _setStatus(String message) {
    _quietStatus = message;
    notifyListeners();
  }
}

class FriendexScope extends InheritedNotifier<FriendexStore> {
  const FriendexScope({
    super.key,
    required FriendexStore store,
    required super.child,
  }) : super(notifier: store);

  static FriendexStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<FriendexScope>();
    assert(scope != null, 'No FriendexScope found in widget tree');
    return scope!.notifier!;
  }
}
