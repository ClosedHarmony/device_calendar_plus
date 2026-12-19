import 'package:device_calendar_plus/device_calendar_plus.dart';
import 'package:device_calendar_plus_ics/device_calendar_plus_ics.dart';
import 'package:test/test.dart';

void main() {
  test('encodes an event with recurrence and reminder', () {
    final event = Event(
      eventId: 'event-1',
      instanceId: 'event-1',
      calendarId: 'calendar-1',
      title: 'Math, 101',
      description: 'Room A\nBring notes',
      location: 'Room A',
      startDate: DateTime.utc(2026, 9, 1, 8),
      endDate: DateTime.utc(2026, 9, 1, 10),
      isAllDay: false,
      availability: EventAvailability.busy,
      status: EventStatus.confirmed,
      timeZone: 'Asia/Shanghai',
      isRecurring: true,
      recurrenceRule: RecurrenceRule.fromRruleString('FREQ=WEEKLY;COUNT=12'),
      reminders: const [Duration(minutes: 15)],
    );

    final ics = IcsCalendar(name: 'Classes', events: [event]).encode();

    expect(ics, contains('BEGIN:VCALENDAR'));
    expect(ics, contains('SUMMARY:Math\\, 101'));
    expect(ics, contains('RRULE:FREQ=WEEKLY;COUNT=12'));
    expect(ics, contains('TRIGGER:-PT15M'));
    expect(ics, endsWith('END:VCALENDAR\r\n'));
  });
}
