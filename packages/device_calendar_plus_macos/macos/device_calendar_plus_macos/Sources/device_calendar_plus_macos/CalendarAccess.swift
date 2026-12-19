import EventKit
import Foundation

enum CalendarPermissionType {
  case write
  case full
}

/// The calendar access this app holds on macOS.
enum CalendarAccess {
  case notDetermined
  case denied
  case restricted
  case fullAccess

  init(granted type: CalendarPermissionType) {
    self = .fullAccess
  }

  init(ekStatus: EKAuthorizationStatus) {
    if #available(macOS 14.0, *) {
      switch ekStatus {
      case .fullAccess: self = .fullAccess
      case .denied: self = .denied
      case .restricted: self = .restricted
      case .notDetermined: self = .notDetermined
      @unknown default: self = .denied
      }
      return
    }
    switch ekStatus {
    case .authorized:
      self = .fullAccess
    case .denied:
      self = .denied
    case .restricted:
      self = .restricted
    case .notDetermined:
      self = .notDetermined
    @unknown default:
      self = .denied
    }
  }

  /// Full access is required for every EventKit operation exposed by this
  /// package on macOS.
  func satisfies(_ required: CalendarPermissionType) -> Bool {
    rank >= CalendarAccess(granted: required).rank
  }

  /// Can't be changed from inside the app — the user must use Settings.
  var isTerminal: Bool { self == .denied || self == .restricted }

  /// How much access this value represents, as a total order. Everything short
  /// of a grant ranks the same: `.notDetermined`, `.denied` and `.restricted`
  /// are different reasons for the same amount of access — none.
  var rank: Int {
    self == .fullAccess ? 1 : 0
  }

  /// The method-channel wire format: Dart's `CalendarPermissionStatus` parses
  /// these by name, so they are contract rather than display strings.
  var wireValue: String {
    switch self {
    case .fullAccess:
      return "granted"
    case .denied:
      return "denied"
    case .restricted:
      return "restricted"
    case .notDetermined:
      return "notDetermined"
    }
  }
}
