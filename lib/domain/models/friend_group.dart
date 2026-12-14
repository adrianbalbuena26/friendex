import 'package:flutter/foundation.dart';

@immutable
class FriendGroup {
  const FriendGroup({
    required this.id,
    required this.name,
    required this.memberIds,
    this.toneKey = 'emerald',
    required this.createdAt,
  });

  final String id;
  final String name;
  final List<String> memberIds;
  final String toneKey; // emerald, cobalt, amber, crimson, plum
  final DateTime createdAt;

  FriendGroup copyWith({
    String? id,
    String? name,
    List<String>? memberIds,
    String? toneKey,
    DateTime? createdAt,
  }) {
    return FriendGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      memberIds: memberIds ?? this.memberIds,
      toneKey: toneKey ?? this.toneKey,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'memberIds': memberIds,
        'toneKey': toneKey,
        'createdAt': createdAt.toIso8601String(),
      };

  factory FriendGroup.fromJson(Map<String, dynamic> json) => FriendGroup(
        id: json['id'] as String,
        name: json['name'] as String,
        memberIds: (json['memberIds'] as List<dynamic>? ?? []).cast<String>(),
        toneKey: json['toneKey'] as String? ?? 'emerald',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
