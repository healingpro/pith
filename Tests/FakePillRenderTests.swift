import AppKit
import SwiftUI
import Testing

@testable import Pith

/// Renders the notch view for a screen without a notch into an offscreen bitmap. Nothing is drawn on screen.
@MainActor
struct FakePillRenderTests {
    static let scale: CGFloat = 2
    static let rendersFolder = URL(filePath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent()
        .appending(path: "build/renders")

    let geometry = NotchGeometry(screen: .external())
    var midX: CGFloat { NotchGeometry.canvas.width / 2 }

    func render(_ state: NotchState, saveAs name: String) throws -> Bitmap {
        let view = NotchView(model: NotchModel(geometry: geometry, state: state))
            .frame(width: NotchGeometry.canvas.width, height: NotchGeometry.canvas.height)
        let renderer = ImageRenderer(content: view)
        renderer.scale = Self.scale
        let image = try #require(renderer.cgImage)

        try FileManager.default.createDirectory(at: Self.rendersFolder, withIntermediateDirectories: true)
        let png = try #require(NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]))
        try png.write(to: Self.rendersFolder.appending(path: "\(name).png"))

        return try #require(Bitmap(image, scale: Self.scale))
    }

    @Test func closedPillIsBlackInsideAndClearOutside() throws {
        let bitmap = try render(NotchState(), saveAs: "fake-pill-closed")
        let pill = geometry.closed

        #expect(bitmap.isOpaqueBlack(at: CGPoint(x: midX, y: pill.height / 2)))
        #expect(bitmap.isOpaqueBlack(at: CGPoint(x: midX - pill.width / 2 + 2, y: 2)))
        #expect(bitmap.isOpaqueBlack(at: CGPoint(x: midX + pill.width / 2 - 2, y: 2)))

        #expect(bitmap.isClear(at: CGPoint(x: midX, y: pill.height + 2)))
        #expect(bitmap.isClear(at: CGPoint(x: midX - pill.width / 2 - 2, y: 2)))
        #expect(bitmap.isClear(at: CGPoint(x: midX + pill.width / 2 + 2, y: 2)))
        #expect(bitmap.isClear(at: CGPoint(x: midX - 200, y: 100)))
    }

    @Test func openPanelIsBlackInsideAndClearOutside() throws {
        var pinned = NotchState()
        pinned.apply(.pressed)
        let bitmap = try render(pinned, saveAs: "fake-pill-open")
        let open = NotchMotion.openSize
        let inset = NotchMotion.openEarRadius + 4

        // Spots inside the outline that the placeholder text leaves empty.
        #expect(bitmap.isOpaqueBlack(at: CGPoint(x: midX, y: open.height - 4)))
        #expect(bitmap.isOpaqueBlack(at: CGPoint(x: midX - open.width / 2 + inset, y: 100)))
        #expect(bitmap.isOpaqueBlack(at: CGPoint(x: midX + open.width / 2 - inset, y: 100)))

        #expect(bitmap.isClear(at: CGPoint(x: midX, y: open.height + 4)))
        #expect(bitmap.isClear(at: CGPoint(x: midX - open.width / 2 - 4, y: 100)))
        #expect(bitmap.isClear(at: CGPoint(x: midX + open.width / 2 + 4, y: 100)))
    }
}

/// Premultiplied RGBA pixels, addressed in points from the top left.
struct Bitmap {
    let width: Int
    let height: Int
    let scale: CGFloat
    let pixels: [UInt8]

    init?(_ image: CGImage, scale: CGFloat) {
        let width = image.width
        let height = image.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = pixels.withUnsafeMutableBytes { buffer in
            guard
                let context = CGContext(
                    data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                    bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return nil }
        self.width = width
        self.height = height
        self.scale = scale
        self.pixels = pixels
    }

    /// The pixel's red, green, blue and alpha bytes.
    func rgba(at point: CGPoint) -> ArraySlice<UInt8> {
        let column = min(max(Int(point.x * scale), 0), width - 1)
        let row = min(max(Int(point.y * scale), 0), height - 1)
        let index = (row * width + column) * 4
        return pixels[index..<index + 4]
    }

    func isOpaqueBlack(at point: CGPoint) -> Bool {
        let pixel = rgba(at: point)
        return pixel.last == 255 && pixel.dropLast().allSatisfy { $0 < 4 }
    }

    func isClear(at point: CGPoint) -> Bool {
        rgba(at: point).last == 0
    }
}
