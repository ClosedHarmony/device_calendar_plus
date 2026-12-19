import 'package:device_calendar_plus/device_calendar_plus.dart';

/// Encodes calendar data as an RFC 5545 iCalendar file.
class IcsCalendar {
  const IcsCalendar({
    required this.name,
    required this.events,
    this.productId = '-//ClosedHarmony//device_calendar_plus//EN',
  });

  final String name;
  final List<Event> events;
  final String productId;

  String encode() {
    final lines = <String>[
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:${_value(productId)}',
      'CALSCALE:GREGORIAN',
      'X-WR-CALNAME:${_value(name)}',
      for (final event in events) ..._eventLines(event),
      'END:VCALENDAR',
    ];
    return '${lines.map(_foldLine).join('\r\n')}\r\n';
  }
}

List<String> _eventLines(Event event) {
  final lines = <String>[
    'BEGIN:VEVENT',
    'UID:${_value(event.eventId)}',
    'DTSTAMP:${_utc(DateTime.now())}',
    if (event.isAllDay)
      'DTSTART;VALUE=DATE:${_date(event.startDate)}'
    else
      'DTSTART${_tzParameter(event.timeZone)}:${_utc(event.startDate)}',
    if (event.isAllDay)
      'DTEND;VALUE=DATE:${_date(event.endDate)}'
    else
      'DTEND${_tzParameter(event.timeZone)}:${_utc(event.endDate)}',
    'SUMMARY:${_value(event.title)}',
    if (event.description != null) 'DESCRIPTION:${_value(event.description!)}',
    if (event.location != null) 'LOCATION:${_value(event.location!)}',
    if (event.url != null) 'URL:${_value(event.url!)}',
    if (event.recurrenceRule != null)
      'RRULE:${event.recurrenceRule!.rruleString}',
    for (final reminder in event.reminders ?? const <Duration>[])
      'BEGIN:VALARM\nACTION:DISPLAY\nDESCRIPTION:${_value(event.title)}\nTRIGGER:-PT${reminder.inMinutes}M\nEND:VALARM',
    'END:VEVENT',
  ];
  return lines.expand((line) => line.split('\n')).toList();
}

String _date(DateTime value) {
  final local = value.toLocal();
  return '${local.year.toString().padLeft(4, '0')}${local.month.toString().padLeft(2, '0')}${local.day.toString().padLeft(2, '0')}';
}

String _utc(DateTime value) {
  final utc = value.toUtc();
  return '${utc.year.toString().padLeft(4, '0')}${utc.month.toString().padLeft(2, '0')}${utc.day.toString().padLeft(2, '0')}T${utc.hour.toString().padLeft(2, '0')}${utc.minute.toString().padLeft(2, '0')}${utc.second.toString().padLeft(2, '0')}Z';
}

String _tzParameter(String? timeZone) =>
    timeZone == null || timeZone.isEmpty ? '' : ';TZID=${_parameter(timeZone)}';

String _parameter(String value) => value.replaceAll(RegExp(r'[;,:]'), '');

String _value(String value) => value
    .replaceAll(r'\', r'\\')
    .replaceAll(';', r'\;')
    .replaceAll(',', r'\,')
    .replaceAll('\r\n', r'\n')
    .replaceAll('\n', r'\n')
    .replaceAll('\r', r'\n');

String _foldLine(String line) {
  if (line.length <= 75) return line;
  final parts = <String>[];
  var remaining = line;
  while (remaining.length > 75) {
    parts.add(remaining.substring(0, 75));
    remaining = remaining.substring(75);
  }
  parts.add(remaining);
  return parts.join('\r\n ');
}
