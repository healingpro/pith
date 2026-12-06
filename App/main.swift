import AppKit

// AppKit, not a SwiftUI App: Pith has no scenes, only the notch panel.
let delegate = AppDelegate()
NSApplication.shared.delegate = delegate
NSApplication.shared.run()
