import '../../domain/models/friend_group.dart';
import '../../domain/models/moment.dart';
import '../../domain/models/person.dart';

/// Generates RFC 5545 `.ics` calendar events locally so iPhone & Android users
/// get native calendar pop-up alerts at their chosen custom date and time
/// without any backend server or cloud push service.
class IcsService {
  /// Builds a timed RFC 5545 `.ics` event with a custom reminder date & time.
  String buildCustomTimedEvent({
    required String uid,
    required String title,
    required String description,
    required DateTime eventDateTime,
    required DateTime reminderDateTime,
    bool repeatYearly = false,
  }) {
    final start = eventDateTime;
    final end = start.add(const Duration(hours: 1));
    final diffMinutes = start.difference(reminderDateTime).inMinutes;

    // If reminder is before the event, use an exact relative trigger;
    // otherwise fire at event start (or exact UTC date-time trigger).
    final String triggerLine;
    if (diffMinutes > 0) {
      triggerLine = 'TRIGGER:-PT${diffMinutes}M';
    } else if (diffMinutes == 0) {
      triggerLine = 'TRIGGER:PT0S';
    } else {
      triggerLine = 'TRIGGER;VALUE=DATE-TIME:${_utcStamp(reminderDateTime)}';
    }

    return [
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//Friendex//Local PWA//EN',
      'CALSCALE:GREGORIAN',
      'BEGIN:VEVENT',
      'UID:$uid@local',
      'DTSTAMP:${_utcStamp(DateTime.now())}',
      'DTSTART:${_localDateTime(start)}',
      'DTEND:${_localDateTime(end)}',
      if (repeatYearly) 'RRULE:FREQ=YEARLY',
      'SUMMARY:${_escape(title)}',
      'DESCRIPTION:${_escape(description)}',
      'BEGIN:VALARM',
      triggerLine,
      'ACTION:DISPLAY',
      'DESCRIPTION:${_escape(title)}',
      'END:VALARM',
      'END:VEVENT',
      'END:VCALENDAR',
      '',
    ].join('\r\n');
  }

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

  String _localDateTime(DateTime d) =>
      '${_dateOnly(d)}T'
      '${d.hour.toString().padLeft(2, '0')}'
      '${d.minute.toString().padLeft(2, '0')}'
      '${d.second.toString().padLeft(2, '0')}';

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
