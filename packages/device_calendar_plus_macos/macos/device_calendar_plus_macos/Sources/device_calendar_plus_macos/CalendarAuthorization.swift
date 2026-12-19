import EventKit
import Foundation

enum CalendarPermissionType { case write, full }

enum CalendarAccess {
  case notDetermined, denied, restricted, fullAccess
  init(granted type: CalendarPermissionType) { self = .fullAccess }
  init(ekStatus: EKAuthorizationStatus) {
    if #available(macOS 14.0, *) {
      switch ekStatus {
      case .fullAccess: self = .fullAccess
      case .denied: self = .denied
      case .restricted: self = .restricted
      case .notDetermined: self = .notDetermined
      @unknown default: self = .denied
      }
    } else {
      switch ekStatus {
      case .authorized: self = .fullAccess
      case .denied: self = .denied
      case .restricted: self = .restricted
      case .notDetermined: self = .notDetermined
      @unknown default: self = .denied
      }
    }
  }
  func satisfies(_ required: CalendarPermissionType) -> Bool { self == .fullAccess }
  var isTerminal: Bool { self == .denied || self == .restricted }
  var rank: Int { self == .fullAccess ? 2 : 0 }
  var wireValue: String {
    switch self {
    case .fullAccess: return "granted"
    case .denied: return "denied"
    case .restricted: return "restricted"
    case .notDetermined: return "notDetermined"
    }
  }
}

protocol CalendarAuthorization {
  var supportsWriteOnly: Bool { get }
  var status: CalendarAccess { get }
  func request(_ tier: CalendarPermissionType, completion: @escaping (Result<Bool, Error>) -> Void)
}

struct EventKitAuthorization: CalendarAuthorization {
  let eventStore: EKEventStore
  var supportsWriteOnly: Bool { false }
  var status: CalendarAccess { CalendarAccess(ekStatus: EKEventStore.authorizationStatus(for: .event)) }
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

final class AccessRecord {
  static let shared = AccessRecord()
  func record(granted tier: CalendarPermissionType) {}
  var current: CalendarAccess? { nil }
}

final class RecordingAuthorization: CalendarAuthorization {
  private let wrapped: CalendarAuthorization
  init(wrapping wrapped: CalendarAuthorization, record: AccessRecord) { self.wrapped = wrapped }
  var supportsWriteOnly: Bool { wrapped.supportsWriteOnly }
  var status: CalendarAccess { wrapped.status }
  func request(_ tier: CalendarPermissionType, completion: @escaping (Result<Bool, Error>) -> Void) { wrapped.request(tier, completion: completion) }
}
