import EventKit
import Foundation

protocol CalendarAuthorization {
  var supportsWriteOnly: Bool { get }
  var status: CalendarAccess { get }
  func request(_ tier: CalendarPermissionType, completion: @escaping (Result<Bool, Error>) -> Void)
}

struct EventKitAuthorization: CalendarAuthorization {
  let eventStore: EKEventStore
  var supportsWriteOnly: Bool { false }
  var status: CalendarAccess {
    CalendarAccess(ekStatus: EKEventStore.authorizationStatus(for: .event))
  }
  func request(_ tier: CalendarPermissionType, completion: @escaping (Result<Bool, Error>) -> Void) {
    if #available(macOS 14.0, *) {
      eventStore.requestFullAccessToEvents { granted, error in
        if let error { completion(.failure(error)) } else { completion(.success(granted)) }
      }
    } else {
      eventStore.requestAccess(to: .event) { granted, error in
        if let error { completion(.failure(error)) } else { completion(.success(granted)) }
      }
    }
  }
}
