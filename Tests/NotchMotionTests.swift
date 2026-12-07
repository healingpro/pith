import Testing

@testable import Pith

struct NotchMotionTests {
    @Test func contentIsHiddenWhileClosedAndFullyShownWhileOpen() {
        #expect(NotchMotion.contentReveal(at: 0) == 0)
        #expect(NotchMotion.contentReveal(at: 1) == 1)
    }

    @Test func contentStaysHiddenUntilThePanelIsMoreThanHalfOpen() {
        #expect(NotchMotion.contentReveal(at: 0.5) == 0)
    }

    @Test func contentRevealNeverGoesBackwardsAsThePanelOpens() {
        let steps = stride(from: -0.2, through: 1.2, by: 0.01).map { NotchMotion.contentReveal(at: $0) }
        #expect(zip(steps, steps.dropFirst()).allSatisfy { $0 <= $1 })
    }

    @Test(arguments: [-0.3, 1.3])
    func contentRevealStaysBetweenHiddenAndShownWhenTheSpringLeavesItsRange(progress: Double) {
        #expect((0...1).contains(NotchMotion.contentReveal(at: progress)))
    }
}
