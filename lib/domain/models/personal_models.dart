import 'package:flutter/foundation.dart';

@immutable
class PersonalPlan {
  const PersonalPlan({
    required this.id,
    required this.title,
    this.notes = '',
    required this.dueDateTime,
    this.isDone = false,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String notes;
  final DateTime dueDateTime;
  final bool isDone;
  final DateTime createdAt;

  PersonalPlan copyWith({
    String? id,
    String? title,
    String? notes,
    DateTime? dueDateTime,
    bool? isDone,
    DateTime? createdAt,
  }) {
    return PersonalPlan(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      dueDateTime: dueDateTime ?? this.dueDateTime,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'notes': notes,
        'dueDateTime': dueDateTime.toIso8601String(),
        'isDone': isDone,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PersonalPlan.fromJson(Map<String, dynamic> json) => PersonalPlan(
        id: json['id'] as String,
        title: json['title'] as String,
        notes: json['notes'] as String? ?? '',
        dueDateTime: DateTime.tryParse(json['dueDateTime'] as String? ?? '') ??
            DateTime.now(),
        isDone: json['isDone'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

@immutable
class BuyItem {
  const BuyItem({
    required this.id,
    required this.name,
    this.note = '',
    this.estimatedPrice,
    this.reminderDateTime,
    this.isBought = false,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String note;
  final double? estimatedPrice;
  final DateTime? reminderDateTime;
  final bool isBought;
  final DateTime createdAt;

  BuyItem copyWith({
    String? id,
    String? name,
    String? note,
    double? estimatedPrice,
    DateTime? reminderDateTime,
    bool? isBought,
    DateTime? createdAt,
  }) {
    return BuyItem(
      id: id ?? this.id,
      name: name ?? this.name,
      note: note ?? this.note,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      reminderDateTime: reminderDateTime ?? this.reminderDateTime,
      isBought: isBought ?? this.isBought,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'note': note,
        'estimatedPrice': estimatedPrice,
        'reminderDateTime': reminderDateTime?.toIso8601String(),
        'isBought': isBought,
        'createdAt': createdAt.toIso8601String(),
      };

  factory BuyItem.fromJson(Map<String, dynamic> json) => BuyItem(
        id: json['id'] as String,
        name: json['name'] as String,
        note: json['note'] as String? ?? '',
        estimatedPrice: (json['estimatedPrice'] as num?)?.toDouble(),
        reminderDateTime: json['reminderDateTime'] != null
            ? DateTime.tryParse(json['reminderDateTime'] as String)
            : null,
        isBought: json['isBought'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

@immutable
class SocialQrCard {
  const SocialQrCard({
    required this.id,
    required this.platform,
    this.handle = '',
    required this.imageId,
    this.toneKey = 'cobalt',
    required this.createdAt,
  });

  final String id;
  final String platform;
  final String handle;
  final String imageId;
  final String toneKey;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'platform': platform,
        'handle': handle,
        'imageId': imageId,
        'toneKey': toneKey,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SocialQrCard.fromJson(Map<String, dynamic> json) => SocialQrCard(
        id: json['id'] as String,
        platform: json['platform'] as String,
        handle: json['handle'] as String? ?? '',
        imageId: json['imageId'] as String,
        toneKey: json['toneKey'] as String? ?? 'cobalt',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

@immutable
class UtangEntry {
  const UtangEntry({
    required this.id,
    required this.personName,
    this.personId,
    required this.amount,
    required this.iOweThem,
    this.note = '',
    this.isPaid = false,
    required this.createdAt,
    this.paidAt,
  });

  final String id;
  final String personName;
  final String? personId;
  final double amount;
  /// `true` = user owes this friend; `false` = friend owes the user.
  final bool iOweThem;
  final String note;
  final bool isPaid;
  final DateTime createdAt;
  final DateTime? paidAt;

  UtangEntry copyWith({
    String? id,
    String? personName,
    String? personId,
    double? amount,
    bool? iOweThem,
    String? note,
    bool? isPaid,
    DateTime? createdAt,
    DateTime? paidAt,
    bool clearPaidAt = false,
  }) {
    return UtangEntry(
      id: id ?? this.id,
      personName: personName ?? this.personName,
      personId: personId ?? this.personId,
      amount: amount ?? this.amount,
      iOweThem: iOweThem ?? this.iOweThem,
      note: note ?? this.note,
      isPaid: isPaid ?? this.isPaid,
      createdAt: createdAt ?? this.createdAt,
      paidAt: clearPaidAt ? null : (paidAt ?? this.paidAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'personName': personName,
        'personId': personId,
        'amount': amount,
        'iOweThem': iOweThem,
        'note': note,
        'isPaid': isPaid,
        'createdAt': createdAt.toIso8601String(),
        'paidAt': paidAt?.toIso8601String(),
      };

  factory UtangEntry.fromJson(Map<String, dynamic> json) => UtangEntry(
        id: json['id'] as String,
        personName: json['personName'] as String,
        personId: json['personId'] as String?,
        amount: (json['amount'] as num).toDouble(),
        iOweThem: json['iOweThem'] as bool? ?? true,
        note: json['note'] as String? ?? '',
        isPaid: json['isPaid'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        paidAt: json['paidAt'] != null
            ? DateTime.tryParse(json['paidAt'] as String)
            : null,
      );
}
