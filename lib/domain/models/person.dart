import 'package:flutter/foundation.dart';

@immutable
class RpgStat {
  const RpgStat({
    required this.name,
    required this.value,
    required this.toneKey,
  });

  final String name;
  final int value; // 0..100
  final String toneKey; // cobalt, emerald, amber, crimson, plum

  RpgStat copyWith({String? name, int? value, String? toneKey}) {
    return RpgStat(
      name: name ?? this.name,
      value: (value ?? this.value).clamp(0, 100),
      toneKey: toneKey ?? this.toneKey,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'value': value,
        'toneKey': toneKey,
      };

  factory RpgStat.fromJson(Map<String, dynamic> json) => RpgStat(
        name: json['name'] as String? ?? 'STAT',
        value: (json['value'] as num?)?.toInt().clamp(0, 100) ?? 75,
        toneKey: json['toneKey'] as String? ?? 'cobalt',
      );
}

@immutable
class Person {
  const Person({
    required this.id,
    required this.dexNumber,
    required this.name,
    this.isFavorite = false,
    this.types = const [],
    this.birthday,
    this.manualAge,
    this.favoriteCake = '',
    this.strength = '',
    this.weakness = '',
    this.signatureMove = '',
    this.likes = const [],
    this.dislikes = const [],
    this.bio = '',
    this.rpgStats = const [],
    this.presetSpriteKey,
    this.pixelAvatarId,
    this.avatarFrameTone = 'emerald',
    required this.createdAt,
    this.isStub = false,
    this.lastCelebratedBirthdayYear,
  });

  final String id;
  final int dexNumber;
  final String name;
  final bool isFavorite;
  final List<String> types;
  final DateTime? birthday;
  final int? manualAge;
  final String favoriteCake;
  final String strength;
  final String weakness;
  final String signatureMove;
  final List<String> likes;
  final List<String> dislikes;
  final String bio;
  final List<RpgStat> rpgStats;
  final String? presetSpriteKey; // 'maya', 'kenji', 'sora', 'leo', or null
  final String? pixelAvatarId; // key in media IndexedDB store
  final String avatarFrameTone; // emerald, cobalt, amber, plum, crimson
  final DateTime createdAt;
  final bool isStub;
  final int? lastCelebratedBirthdayYear;

  String get formattedDexNumber => '#${dexNumber.toString().padLeft(3, '0')}';

  int? get displayAge {
    if (manualAge != null) return manualAge;
    if (birthday == null) return null;
    final now = DateTime.now();
    int age = now.year - birthday!.year;
    final hadBirthdayThisYear = (now.month > birthday!.month) ||
        (now.month == birthday!.month && now.day >= birthday!.day);
    if (!hadBirthdayThisYear) age--;
    return age < 0 ? 0 : age;
  }

  /// Calendar year of the next upcoming birthday from [referenceDate].
  int? nextBirthdayYear([DateTime? referenceDate]) {
    if (birthday == null) return null;
    final ref = referenceDate ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    var next = DateTime(today.year, birthday!.month, birthday!.day);
    if (next.isBefore(today)) {
      next = DateTime(today.year + 1, birthday!.month, birthday!.day);
    }
    return next.year;
  }

  /// Days until next birthday from [referenceDate] (0 = today).
  int? daysUntilBirthday([DateTime? referenceDate]) {
    if (birthday == null) return null;
    final ref = referenceDate ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    var next = DateTime(today.year, birthday!.month, birthday!.day);
    if (next.isBefore(today)) {
      next = DateTime(today.year + 1, birthday!.month, birthday!.day);
    }
    return next.difference(today).inDays;
  }

  static List<RpgStat> defaultStats() => const [
        RpgStat(name: 'HUMOR', value: 80, toneKey: 'cobalt'),
        RpgStat(name: 'RELIABILITY', value: 85, toneKey: 'emerald'),
        RpgStat(name: 'ENERGY', value: 75, toneKey: 'amber'),
        RpgStat(name: 'WARMTH', value: 85, toneKey: 'crimson'),
        RpgStat(name: 'CRAFT', value: 78, toneKey: 'plum'),
      ];

  Person copyWith({
    String? id,
    int? dexNumber,
    String? name,
    bool? isFavorite,
    List<String>? types,
    DateTime? birthday,
    bool clearBirthday = false,
    int? manualAge,
    bool clearManualAge = false,
    String? favoriteCake,
    String? strength,
    String? weakness,
    String? signatureMove,
    List<String>? likes,
    List<String>? dislikes,
    String? bio,
    List<RpgStat>? rpgStats,
    String? presetSpriteKey,
    String? pixelAvatarId,
    String? avatarFrameTone,
    DateTime? createdAt,
    bool? isStub,
    int? lastCelebratedBirthdayYear,
  }) {
    return Person(
      id: id ?? this.id,
      dexNumber: dexNumber ?? this.dexNumber,
      name: name ?? this.name,
      isFavorite: isFavorite ?? this.isFavorite,
      types: types ?? this.types,
      birthday: clearBirthday ? null : (birthday ?? this.birthday),
      manualAge: clearManualAge ? null : (manualAge ?? this.manualAge),
      favoriteCake: favoriteCake ?? this.favoriteCake,
      strength: strength ?? this.strength,
      weakness: weakness ?? this.weakness,
      signatureMove: signatureMove ?? this.signatureMove,
      likes: likes ?? this.likes,
      dislikes: dislikes ?? this.dislikes,
      bio: bio ?? this.bio,
      rpgStats: rpgStats ?? this.rpgStats,
      presetSpriteKey: presetSpriteKey ?? this.presetSpriteKey,
      pixelAvatarId: pixelAvatarId ?? this.pixelAvatarId,
      avatarFrameTone: avatarFrameTone ?? this.avatarFrameTone,
      createdAt: createdAt ?? this.createdAt,
      isStub: isStub ?? this.isStub,
      lastCelebratedBirthdayYear:
          lastCelebratedBirthdayYear ?? this.lastCelebratedBirthdayYear,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'dexNumber': dexNumber,
        'name': name,
        'isFavorite': isFavorite,
        'types': types,
        'birthday': birthday?.toIso8601String(),
        'manualAge': manualAge,
        'favoriteCake': favoriteCake,
        'strength': strength,
        'weakness': weakness,
        'signatureMove': signatureMove,
        'likes': likes,
        'dislikes': dislikes,
        'bio': bio,
        'rpgStats': rpgStats.map((s) => s.toJson()).toList(),
        'presetSpriteKey': presetSpriteKey,
        'pixelAvatarId': pixelAvatarId,
        'avatarFrameTone': avatarFrameTone,
        'createdAt': createdAt.toIso8601String(),
        'isStub': isStub,
        'lastCelebratedBirthdayYear': lastCelebratedBirthdayYear,
      };

  factory Person.fromJson(Map<String, dynamic> json) => Person(
        id: json['id'] as String,
        dexNumber: (json['dexNumber'] as num).toInt(),
        name: json['name'] as String,
        isFavorite: json['isFavorite'] as bool? ?? false,
        types: (json['types'] as List<dynamic>? ?? []).cast<String>(),
        birthday: json['birthday'] != null
            ? DateTime.tryParse(json['birthday'] as String)
            : null,
        manualAge: (json['manualAge'] as num?)?.toInt(),
        favoriteCake: json['favoriteCake'] as String? ?? '',
        strength: json['strength'] as String? ?? '',
        weakness: json['weakness'] as String? ?? '',
        signatureMove: json['signatureMove'] as String? ?? '',
        likes: (json['likes'] as List<dynamic>? ?? []).cast<String>(),
        dislikes: (json['dislikes'] as List<dynamic>? ?? []).cast<String>(),
        bio: json['bio'] as String? ?? '',
        rpgStats: (json['rpgStats'] as List<dynamic>? ?? [])
            .map((e) => RpgStat.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        presetSpriteKey: json['presetSpriteKey'] as String?,
        pixelAvatarId: json['pixelAvatarId'] as String?,
        avatarFrameTone: json['avatarFrameTone'] as String? ?? 'emerald',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        isStub: json['isStub'] as bool? ?? false,
        lastCelebratedBirthdayYear:
            (json['lastCelebratedBirthdayYear'] as num?)?.toInt(),
      );
}
