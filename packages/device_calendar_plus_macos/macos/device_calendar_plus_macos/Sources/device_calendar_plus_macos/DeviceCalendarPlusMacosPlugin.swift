import FlutterMacOS
import EventKit
import AppKit

public class DeviceCalendarPlusMacosPlugin: NSObject, FlutterPlugin {
  private let eventStore = EKEventStore()
  private lazy var permissionService = PermissionService(authorization: EventKitAuthorization(eventStore: eventStore))
  private lazy var calendarService = CalendarService(eventStore: eventStore, permissionService: permissionService)
  private lazy var eventsService = EventsService(eventStore: eventStore, permissionService: permissionService)
  private let providerQueue = DispatchQueue(label: "to.bullet.device_calendar_plus.provider.macos")

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "device_calendar_plus_macos", binaryMessenger: registrar.messenger)
    let instance = DeviceCalendarPlusMacosPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "requestPermissions": permissionService.requestPermissions(writeOnly: false) { self.reply($0, result) }
    case "hasPermissions": reply(permissionService.hasPermissions(), result)
    case "openAppSettings": NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars")!); result(nil)
    case "listCalendars": run(result) { self.calendarService.listCalendars(completion: $0) }
    case "listSources": run(result) { self.calendarService.listSources(completion: $0) }
    case "createCalendar": calendar(call, result, action: { self.calendarService.createCalendar(name: $0, colorHex: $1, sourceId: $2, completion: $3) })
    case "updateCalendar": updateCalendar(call, result)
    case "deleteCalendar": deleteCalendar(call, result)
    case "listEvents": listEvents(call, result)
    case "getEvent": getEvent(call, result)
    case "createEvent": createEvent(call, result)
    case "deleteEvent": deleteEvent(call, result)
    case "updateEvent": updateEvent(call, result)
    case "updateRecurring": updateRecurring(call, result)
    case "deleteRecurring": deleteRecurring(call, result)
    case "showEventModal", "showCreateEventModal": result(FlutterError(code: "not_supported", message: "Native calendar modals are not available on macOS", details: nil))
    default: result(FlutterMethodNotImplemented)
    }
  }

  private func reply<T>(_ value: Result<T, CalendarError>, _ result: @escaping FlutterResult) { switch value { case .success(let value): result(value); case .failure(let e): result(FlutterError(code: e.code, message: e.message, details: nil)) } }
  private func run<T>(_ result: @escaping FlutterResult, _ work: @escaping (@escaping (Result<T, CalendarError>) -> Void) -> Void) { providerQueue.async { work { self.reply($0, result) } } }
  private func invalid(_ result: @escaping FlutterResult) { result(FlutterError(code: PlatformExceptionCodes.invalidArguments, message: "Invalid calendar arguments", details: nil)) }
  private func args(_ call: FlutterMethodCall) -> [String: Any]? { call.arguments as? [String: Any] }
  private func i64(_ value: Any?) -> Int64? { if let v = value as? Int64 { return v }; if let v = value as? Int { return Int64(v) }; if let v = value as? NSNumber { return v.int64Value }; return nil }

  private func calendar(call: FlutterMethodCall, _ result: @escaping FlutterResult, action: @escaping (String, String?, String?, @escaping (Result<String, CalendarError>) -> Void) -> Void) { guard let a = args(call), let name = a["name"] as? String else { invalid(result); return }; run(result) { action(name, a["colorHex"] as? String, a["sourceId"] as? String, $0) } }
  private func updateCalendar(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) { guard let a=args(call), let id=a["calendarId"] as? String else { invalid(result); return }; run(result) { self.calendarService.updateCalendar(calendarId:id,name:a["name"] as? String,colorHex:a["colorHex"] as? String,completion:$0) } }
  private func deleteCalendar(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) { guard let a=args(call), let id=a["calendarId"] as? String else { invalid(result); return }; run(result) { self.calendarService.deleteCalendar(calendarId:id,completion:$0) } }
  private func listEvents(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) { guard let a=args(call), let s=i64(a["startDate"]), let e=i64(a["endDate"]) else { invalid(result); return }; run(result) { self.eventsService.retrieveEvents(startDate:Date(millis:s),endDate:Date(millis:e),calendarIds:a["calendarIds"] as? [String],completion:$0) } }
  private func getEvent(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) { guard let a=args(call), let id=a["eventId"] as? String else { invalid(result); return }; run(result) { self.eventsService.getEvent(eventId:id,timestamp:self.i64(a["timestamp"]),completion:$0) } }
  private func createEvent(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) { guard let a=args(call),let title=a["title"] as? String,let s=i64(a["startDate"]),let e=i64(a["endDate"]),let allDay=a["isAllDay"] as? Bool,let availability=a["availability"] as? String else { invalid(result); return }; run(result) { self.eventsService.createEvent(calendarId:a["calendarId"] as? String,title:title,startDate:Date(millis:s),endDate:Date(millis:e),isAllDay:allDay,description:a["description"] as? String,location:a["location"] as? String,url:a["url"] as? String,timeZone:a["timeZone"] as? String,availability:availability,recurrenceRule:a["recurrenceRule"] as? String,reminders:a["reminders"] as? [Int],completion:$0) } }
  private func deleteEvent(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) { guard let a=args(call),let id=a["eventId"] as? String else { invalid(result); return }; run(result) { self.eventsService.deleteEvent(eventId:id,timestamp:self.i64(a["timestamp"]),completion:$0) } }
  private func updateEvent(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) { guard let a=args(call),let id=a["eventId"] as? String else { invalid(result); return }; let patch=EventFieldPatch(args:a); run(result) { self.eventsService.updateEvent(eventId:id,timestamp:self.i64(a["timestamp"]),startDate:self.i64(a["startDate"]).map { Date(millis:$0) },endDate:self.i64(a["endDate"]).map { Date(millis:$0) },patch:patch,completion:$0) } }
  private func updateRecurring(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) { guard let a=args(call),let id=a["eventId"] as? String,let span=a["span"] as? String else { invalid(result); return }; let patch=EventFieldPatch(args:a); run(result) { self.eventsService.updateRecurring(eventId:id,timestamp:self.i64(a["timestamp"]),span:span,newStartMillis:self.i64(a["newStartMillis"]),durationMinutes:a["durationMinutes"] as? Int,recurrenceRule:a["recurrenceRule"] as? String,patch:patch,completion:$0) } }
  private func deleteRecurring(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) { guard let a=args(call),let id=a["eventId"] as? String,let span=a["span"] as? String else { invalid(result); return }; run(result) { self.eventsService.deleteRecurring(eventId:id,timestamp:self.i64(a["timestamp"]),span:span,completion:$0) } }
}