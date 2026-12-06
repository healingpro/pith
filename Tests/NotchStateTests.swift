import Testing

@testable import Pith

struct NotchStateTests {
    struct Transition: CustomTestStringConvertible, Sendable {
        let name: String
        let events: [NotchState.Event]
        let hovering: Bool
        let pinned: Bool
        let expanded: Bool

        var testDescription: String { name }
    }

    @Test(arguments: [
        Transition(name: "hover in", events: [.pointerEntered], hovering: true, pinned: false, expanded: true),
        Transition(
            name: "hover out", events: [.pointerEntered, .pointerExited], hovering: false, pinned: false,
            expanded: false),
        Transition(
            name: "press while hovering", events: [.pointerEntered, .pressed], hovering: true, pinned: true,
            expanded: true),
        Transition(
            name: "hover out while pinned", events: [.pointerEntered, .pressed, .pointerExited], hovering: false,
            pinned: true, expanded: true),
        Transition(
            name: "press while pinned", events: [.pointerEntered, .pressed, .pressed], hovering: true,
            pinned: false, expanded: true),
        Transition(
            name: "hover out after unpinning", events: [.pointerEntered, .pressed, .pressed, .pointerExited],
            hovering: false, pinned: false, expanded: false),
    ])
    func transition(_ transition: Transition) {
        var state = NotchState()
        for event in transition.events {
            state.apply(event)
        }
        #expect(state.hovering == transition.hovering)
        #expect(state.pinned == transition.pinned)
        #expect(state.expanded == transition.expanded)
    }

    @Test func startsClosed() {
        #expect(!NotchState().expanded)
    }
}
