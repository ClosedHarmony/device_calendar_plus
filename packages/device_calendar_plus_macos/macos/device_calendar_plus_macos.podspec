Pod::Spec.new do |s|
  s.name             = 'device_calendar_plus_macos'
  s.version          = '0.13.0'
  s.summary          = 'macOS EventKit implementation for device_calendar_plus.'
  s.description      = 'macOS EventKit implementation maintained by ClosedHarmony.'
  s.homepage         = 'https://github.com/ClosedHarmony/device_calendar_plus'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'ClosedHarmony' => 'https://github.com/ClosedHarmony' }
  s.source           = { :path => '.' }
  s.source_files     = 'device_calendar_plus_macos/Sources/device_calendar_plus_macos/**/*.swift'
  s.dependency 'FlutterMacOS'
  s.platform = :osx, '10.15'
  s.swift_version = '5.0'
end