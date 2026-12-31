import XCTest
@testable import Tokedex

@MainActor
final class PlaceScenesLoreHisuiTests: XCTestCase {
    private typealias Draw = @Sendable (Double, inout EggCanvas) -> Void

    private let scenes: [(String, Draw)] = [
        ("obsidianFieldlands", DungeonSprites.obsidianFieldlandsLore),
        ("crimsonMirelands", DungeonSprites.crimsonMirelandsLore),
        ("cobaltCoastlands", DungeonSprites.cobaltCoastlandsLore),
        ("coronetHighlands", DungeonSprites.coronetHighlandsLore),
        ("alabasterIcelands", DungeonSprites.alabasterIcelandsLore),
    ]

    private func pixels(_ draw: Draw) throws -> Data {
        var canvas = EggCanvas(size: 64)
        draw(0, &canvas)
        return try XCTUnwrap(canvas.image()?.dataProvider?.data as Data?)
    }

    func testEveryHisuiPlaceDrawsItsLoreScene() throws {
        for (key, draw) in scenes {
            let image = DungeonSprites.image(DungeonID(place: key))
            XCTAssertEqual(try XCTUnwrap(image?.dataProvider?.data as Data?), try pixels(draw), key)
            XCTAssertNotNil(DungeonSprites.trimmedImage(DungeonID(place: key)), key)
        }
    }

    func testTheFiveScenesDiffer() throws {
        XCTAssertEqual(Set(try scenes.map { try pixels($0.1) }).count, scenes.count)
    }
}
