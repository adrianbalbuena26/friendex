import '../../domain/models/friend_group.dart';
import '../../domain/models/moment.dart';
import '../../domain/models/person.dart';

/// Generates RFC 5545 `.ics` calendar events locally so iPhone & Android users
/// get native calendar alerts without any backend server or cloud push service.
class IcsService {
  String buildBirthdayEvent(Person person) {
    final bday = person.birthday;
    if (bday == null) return '';
    final now = DateTime.now();
    var target = DateTime(now.year, bday.month, bday.day);
    final today = DateTime(now.year, now.month, now.day);
    if (target.isBefore(today)) {
      target = DateTime(now.year + 1, bday.month, bday.day);
    }
    final nextDay = target.add(const Duration(days: 1));
    final cakeNote = person.favoriteCake.isNotEmpty
        ? 'Favorite cake: ${person.favoriteCake}'
        : 'Remembered via Friendex';

    return [
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//Friendex//Local PWA//EN',
      'CALSCALE:GREGORIAN',
      'BEGIN:VEVENT',
      'UID:friendex-bday-${person.id}@local',
      'DTSTAMP:${_utcStamp(DateTime.now())}',
      'DTSTART;VALUE=DATE:${_dateOnly(target)}',
      'DTEND;VALUE=DATE:${_dateOnly(nextDay)}',
      'RRULE:FREQ=YEARLY',
      'SUMMARY:${_escape("${person.name}'s Birthday")}',
      'DESCRIPTION:${_escape("$cakeNote\\nSaved privately on your phone with Friendex.")}',
      'BEGIN:VALARM',
      'TRIGGER:-P5D',
      'ACTION:DISPLAY',
      'DESCRIPTION:${_escape("${person.name}'s Birthday is in 5 days!")}',
      'END:VALARM',
      'BEGIN:VALARM',
      'TRIGGER:-P1D',
      'ACTION:DISPLAY',
      'DESCRIPTION:${_escape("${person.name}'s Birthday is tomorrow!")}',
      'END:VALARM',
      'END:VEVENT',
      'END:VCALENDAR',
      '',
    ].join('\r\n');
  }

  String buildPlanEvent(
    FollowUpReminder plan, {
    Person? person,
    FriendGroup? group,
  }) {
    final day = DateTime(
      plan.dueDate.year,
      plan.dueDate.month,
      plan.dueDate.day,
    );
    final nextDay = day.add(const Duration(days: 1));
    final who = group != null
        ? ' (${group.name})'
        : (person != null ? ' (${person.name})' : '');

    return [
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//Friendex//Local PWA//EN',
      'CALSCALE:GREGORIAN',
      'BEGIN:VEVENT',
      'UID:friendex-plan-${plan.id}@local',
      'DTSTAMP:${_utcStamp(DateTime.now())}',
      'DTSTART;VALUE=DATE:${_dateOnly(day)}',
      'DTEND;VALUE=DATE:${_dateOnly(nextDay)}',
      'SUMMARY:${_escape("${plan.title}$who")}',
      'DESCRIPTION:${_escape("Plan created in Friendex (100% local).")}',
      'BEGIN:VALARM',
      'TRIGGER:-P5D',
      'ACTION:DISPLAY',
      'DESCRIPTION:${_escape("${plan.title} is in 5 days!")}',
      'END:VALARM',
      'BEGIN:VALARM',
      'TRIGGER:-P1D',
      'ACTION:DISPLAY',
      'DESCRIPTION:${_escape("${plan.title} is tomorrow!")}',
      'END:VALARM',
      'END:VEVENT',
      'END:VCALENDAR',
      '',
    ].join('\r\n');
  }

  String _dateOnly(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}'
      '${d.month.toString().padLeft(2, '0')}'
      '${d.day.toString().padLeft(2, '0')}';

  String _utcStamp(DateTime d) {
    final u = d.toUtc();
    return '${_dateOnly(u)}T'
        '${u.hour.toString().padLeft(2, '0')}'
        '${u.minute.toString().padLeft(2, '0')}'
        '${u.second.toString().padLeft(2, '0')}Z';
  }

  String _escape(String s) => s
      .replaceAll('\\', '\\\\')
      .replaceAll(';', '\\;')
      .replaceAll(',', '\\,')
      .replaceAll('\n', '\\n');
}
