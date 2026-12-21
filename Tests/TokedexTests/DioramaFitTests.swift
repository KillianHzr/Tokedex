import XCTest
@testable import Tokedex

/// Dylan's review on the demo (2026-12-21): several dioramas lost the bottom of their ground past the 64 pixels.
@MainActor
final class DioramaFitTests: XCTestCase {
    private func everyDiorama(_ body: (DungeonID, VillainRoster) throws -> Void) rethrows {
        let saved = VillainRoster.current
        defer { VillainRoster.current = saved }
        for roster in [VillainRoster.original, .eleven] {
            VillainRoster.current = roster
            let others = roster == .original ? DungeonCatalog.all.map(\.id).filter { $0.villain == nil } : []
            for id in others + roster.teams.map(\.hideoutID) { try body(id, roster) }
        }
    }

    private func drawn(_ id: DungeonID, size: Int) -> EggCanvas {
        var canvas = EggCanvas(size: size)
        DungeonSprites.draw(id)(DungeonSprites.still(id), &canvas)
        return canvas
    }

    private func rows(_ image: CGImage?) throws -> ClosedRange<Int>? {
        let image = try XCTUnwrap(image)
        let width = image.width, height = image.height
        let context = try XCTUnwrap(CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                              space: CGColorSpaceCreateDeviceRGB(),
                                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        let pixels = try XCTUnwrap(context.data).bindMemory(to: UInt8.self, capacity: width * height * 4)
        let filled = (0..<height).filter { y in (0..<min(64, width)).contains { pixels[(y * width + $0) * 4 + 3] > 0 } }
        guard let top = filled.first, let bottom = filled.last else { return nil }
        return top...bottom
    }

    func testEveryDioramaShowsItsWholeHeight() throws {
        try everyDiorama { id, roster in
            let whole = try XCTUnwrap(try rows(drawn(id, size: 96).image()), id.rawValue)
            let shown = try XCTUnwrap(try rows(DungeonSprites.image(id)), id.rawValue)
            XCTAssertEqual(shown.count, whole.count, "\(id.rawValue) (\(roster))")
        }
    }

    func testADioramaThatFitsIsDrawnAsBefore() throws {
        var fitting = 0
        try everyDiorama { id, roster in
            guard let whole = try rows(drawn(id, size: 96).image()), whole.upperBound <= 63 else { return }
            fitting += 1
            XCTAssertEqual(DungeonSprites.image(id)?.dataProvider?.data as Data?,
                           drawn(id, size: 64).image()?.dataProvider?.data as Data?, "\(id.rawValue) (\(roster))")
        }
        XCTAssertGreaterThan(fitting, 100)
    }
}
