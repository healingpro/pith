import CoreGraphics
import Testing

@testable import Pith

struct NotchGeometryTests {
    @Test func notchScreenClosesToTheHardwareNotch() {
        let geometry = NotchGeometry(screen: .builtInWithNotch)
        #expect(geometry.hasNotch)
        #expect(geometry.closed == CGSize(width: 185, height: 32))
    }

    @Test func screenWithoutNotchGetsAMenuBarTallPill() {
        let geometry = NotchGeometry(screen: .external())
        #expect(!geometry.hasNotch)
        #expect(geometry.closed == CGSize(width: 180, height: 24))
        #expect(geometry.windowFrame.midX == 960)
    }

    @Test func hiddenMenuBarFallsBackTo24Points() {
        let geometry = NotchGeometry(screen: .external(menuBarHeight: 0))
        #expect(geometry.closed == CGSize(width: 180, height: 24))
    }

    @Test(arguments: [
        CGRect(x: 0, y: 0, width: 1512, height: 982),
        CGRect(x: -1920, y: 300, width: 1920, height: 1080),
        CGRect(x: 1512, y: -200, width: 2560, height: 1440),
    ])
    func windowIsTheCanvasTopCentredOnItsScreen(frame: CGRect) {
        let window = NotchGeometry(screen: .external(frame: frame)).windowFrame
        #expect(window.size == NotchGeometry.canvas)
        #expect(window.midX == frame.midX)
        #expect(window.maxY == frame.maxY)
    }

    @Test func prefersTheScreenWithANotch() {
        let screens: [ScreenInfo] = [.external(), .builtInWithNotch]
        #expect(ScreenInfo.preferred(in: screens) == .builtInWithNotch)
    }

    @Test func withoutANotchPrefersThePrimaryScreen() {
        let primary = ScreenInfo.external()
        let secondary = ScreenInfo.external(frame: CGRect(x: 1920, y: 0, width: 2560, height: 1440))
        #expect(ScreenInfo.preferred(in: [primary, secondary]) == primary)
        #expect(ScreenInfo.preferred(in: []) == nil)
    }
}
