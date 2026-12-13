import 'package:flutter/foundation.dart';
import 'moment.dart';
import 'person.dart';

@immutable
class RecapPhotoItem {
  const RecapPhotoItem({
    required this.title,
    required this.dateLabel,
    required this.personLabel,
    this.photoId,
    this.samplePhotoKey,
  });

  final String title;
  final String dateLabel;
  final String personLabel;
  final String? photoId;
  final String? samplePhotoKey;
}

@immutable
class CompanionRank {
  const CompanionRank({
    required this.person,
    required this.meetupCount,
    required this.streakDays,
  });

  final Person person;
  final int meetupCount;
  final int streakDays;
}

@immutable
class MonthRecap {
  const MonthRecap({
    required this.year,
    required this.month,
    required this.totalMeetups,
    required this.totalNotes,
    required this.photoCount,
    required this.bestStreakDays,
    required this.bestStreakPerson,
    required this.mostSeenPerson,
    required this.mostSeenCount,
    required this.newPeople,
    required this.photos,
    required this.leaderboard,
    required this.highlights,
  });

  final int year;
  final int month;
  final int totalMeetups;
  final int totalNotes;
  final int photoCount;
  final int bestStreakDays;
  final Person? bestStreakPerson;
  final Person? mostSeenPerson;
  final int mostSeenCount;
  final List<Person> newPeople;
  final List<RecapPhotoItem> photos;
  final List<CompanionRank> leaderboard;
  final List<Moment> highlights;

  String get monthShort => _monthShortNames[month - 1];
  String get monthFull => _monthFullNames[month - 1];
  String get cartridgeCode => '#${month.toString().padLeft(2, '0')}';

  static const _monthShortNames = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
  ];

  static const _monthFullNames = [
    'JANUARY', 'FEBRUARY', 'MARCH', 'APRIL', 'MAY', 'JUNE',
    'JULY', 'AUGUST', 'SEPTEMBER', 'OCTOBER', 'NOVEMBER', 'DECEMBER',
  ];
}
