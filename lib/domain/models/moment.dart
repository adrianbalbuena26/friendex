import 'package:flutter/foundation.dart';

@immutable
class Moment {
  const Moment({
    required this.id,
    required this.personIds,
    required this.timestamp,
    this.groupId,
    this.isInPerson = true,
    this.note = '',
    this.location = '',
    this.photoIds = const [],
    this.samplePhotoKey,
    this.followUpId,
  });

  final String id;
  final List<String> personIds;
  final DateTime timestamp;
  final String? groupId;
  final bool isInPerson;
  final String note;
  final String location;
  final List<String> photoIds; // up to 4 IDs stored in IndexedDB media store
  final String? samplePhotoKey; // optional built-in pixel sample ('matcha', 'ramen', 'park', 'cake')
  final String? followUpId;

  DateTime get calendarDay =>
      DateTime(timestamp.year, timestamp.month, timestamp.day);

  Moment copyWith({
    String? id,
    List<String>? personIds,
    DateTime? timestamp,
    String? groupId,
    bool clearGroupId = false,
    bool? isInPerson,
    String? note,
    String? location,
    List<String>? photoIds,
    String? samplePhotoKey,
    String? followUpId,
  }) {
    return Moment(
      id: id ?? this.id,
      personIds: personIds ?? this.personIds,
      timestamp: timestamp ?? this.timestamp,
      groupId: clearGroupId ? null : (groupId ?? this.groupId),
      isInPerson: isInPerson ?? this.isInPerson,
      note: note ?? this.note,
      location: location ?? this.location,
      photoIds: photoIds ?? this.photoIds,
      samplePhotoKey: samplePhotoKey ?? this.samplePhotoKey,
      followUpId: followUpId ?? this.followUpId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'personIds': personIds,
        'timestamp': timestamp.toIso8601String(),
        'groupId': groupId,
        'isInPerson': isInPerson,
        'note': note,
        'location': location,
        'photoIds': photoIds,
        'samplePhotoKey': samplePhotoKey,
        'followUpId': followUpId,
      };

  factory Moment.fromJson(Map<String, dynamic> json) => Moment(
        id: json['id'] as String,
        personIds: (json['personIds'] as List<dynamic>? ?? []).cast<String>(),
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
            DateTime.now(),
        groupId: json['groupId'] as String?,
        isInPerson: json['isInPerson'] as bool? ?? true,
        note: json['note'] as String? ?? '',
        location: json['location'] as String? ?? '',
        photoIds: (json['photoIds'] as List<dynamic>? ?? []).cast<String>(),
        samplePhotoKey: json['samplePhotoKey'] as String?,
        followUpId: json['followUpId'] as String?,
      );
}

@immutable
class FollowUpReminder {
  const FollowUpReminder({
    required this.id,
    this.personId,
    this.groupId,
    required this.title,
    required this.dueDate,
    this.isDone = false,
  });

  final String id;
  final String? personId;
  final String? groupId;
  final String title;
  final DateTime dueDate;
  final bool isDone;

  int daysFrom([DateTime? reference]) {
    final ref = reference ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return due.difference(today).inDays;
  }

  FollowUpReminder copyWith({
    String? id,
    String? personId,
    String? groupId,
    String? title,
    DateTime? dueDate,
    bool? isDone,
  }) {
    return FollowUpReminder(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      groupId: groupId ?? this.groupId,
      title: title ?? this.title,
      dueDate: dueDate ?? this.dueDate,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'personId': personId,
        'groupId': groupId,
        'title': title,
        'dueDate': dueDate.toIso8601String(),
        'isDone': isDone,
      };

  factory FollowUpReminder.fromJson(Map<String, dynamic> json) =>
      FollowUpReminder(
        id: json['id'] as String,
        personId: json['personId'] as String?,
        groupId: json['groupId'] as String?,
        title: json['title'] as String,
        dueDate: DateTime.tryParse(json['dueDate'] as String? ?? '') ??
            DateTime.now(),
        isDone: json['isDone'] as bool? ?? false,
      );
}
