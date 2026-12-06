import Observation

/// Whether the notch is open. Hovering opens it for as long as the pointer stays, and a press pins or unpins it.
struct NotchState: Equatable {
    enum Event {
        case pointerEntered
        case pointerExited
        case pressed
    }

    private(set) var hovering = false
    private(set) var pinned = false

    var expanded: Bool { hovering || pinned }

    mutating func apply(_ event: Event) {
        switch event {
        case .pointerEntered: hovering = true
        case .pointerExited: hovering = false
        case .pressed: pinned.toggle()
        }
    }
}

/// What the notch view draws from. AppKit feeds it presses and screen changes, SwiftUI feeds it hover.
@MainActor @Observable
final class NotchModel {
    var state: NotchState
    var geometry: NotchGeometry

    init(geometry: NotchGeometry, state: NotchState = NotchState()) {
        self.geometry = geometry
        self.state = state
    }
}
