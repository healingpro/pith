import Observation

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

@MainActor @Observable
final class NotchModel {
    var state: NotchState
    var geometry: NotchGeometry

    init(geometry: NotchGeometry, state: NotchState = NotchState()) {
        self.geometry = geometry
        self.state = state
    }
}
