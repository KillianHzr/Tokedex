import XCTest
@testable import Tokedex

@MainActor
final class PlaceScenesLoreGalarTests: XCTestCase {
    private typealias Draw = @Sendable (Double, inout EggCanvas) -> Void

    private let scenes: [(String, Draw)] = [
        ("glimwoodTangle", DungeonSprites.glimwoodTangleLore),
        ("slumberingWeald", DungeonSprites.slumberingWealdLore),
        ("energyPlant", DungeonSprites.energyPlantLore),
        ("dynaTreeHill", DungeonSprites.dynaTreeHillLore),
        ("masterDojo", DungeonSprites.masterDojoLore),
        ("crownShrine", DungeonSprites.crownShrineLore),
        ("splitDecisionRuins", DungeonSprites.splitDecisionRuinsLore),
        ("okoyaForest", DungeonSprites.okoyaForestLore),
    ]

    private func pixels(_ draw: Draw) throws -> Data {
        var canvas = EggCanvas(size: 64)
        draw(0, &canvas)
        return try XCTUnwrap(canvas.image()?.dataProvider?.data as Data?)
    }

    func testEveryGalarPlaceDrawsItsLoreScene() throws {
        for (key, draw) in scenes {
            let image = DungeonSprites.image(DungeonID(place: key))
            XCTAssertEqual(try XCTUnwrap(image?.dataProvider?.data as Data?), try pixels(draw), key)
            XCTAssertNotNil(DungeonSprites.trimmedImage(DungeonID(place: key)), key)
        }
    }

    func testTheEightScenesDiffer() throws {
        XCTAssertEqual(Set(try scenes.map { try pixels($0.1) }).count, scenes.count)
    }
}
