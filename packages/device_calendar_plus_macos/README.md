# device_calendar_plus_macos

The macOS EventKit implementation for [device_calendar_plus](../device_calendar_plus). This package is maintained by ClosedHarmony and preserves the upstream MIT license and attribution.

macOS supports calendar permissions, sources, calendar CRUD, event CRUD, recurrence, reminders, attendees, availability, time zones, and event querying. Native iOS-style modal editors are unavailable on macOS and return `not_supported`.

The host application's macOS `Info.plist` must declare `NSCalendarsUsageDescription` before requesting access. The plugin reports a configuration error with the required key when it is missing.
