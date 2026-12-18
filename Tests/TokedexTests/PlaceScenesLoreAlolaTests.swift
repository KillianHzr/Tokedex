import XCTest
@testable import Tokedex

@MainActor
final class PlaceScenesLoreAlolaTests: XCTestCase {
    private typealias Draw = @Sendable (Double, inout EggCanvas) -> Void

    private let scenes: [(String, Draw)] = [
        ("thriftyMegamartAbandonedSite", DungeonSprites.thriftyMegamartAbandonedSiteLore),
        ("vastPoniCanyon", DungeonSprites.vastPoniCanyonLore),
        ("tenCaratHill", DungeonSprites.tenCaratHillLore),
        ("aetherParadise", DungeonSprites.aetherParadiseLore),
        ("altarOfTheSunne", DungeonSprites.altarOfTheSunneLore),
        ("altarOfTheMoone", DungeonSprites.altarOfTheMooneLore),
        ("ruinsOfConflict", DungeonSprites.ruinsOfConflictLore),
        ("ruinsOfLife", DungeonSprites.ruinsOfLifeLore),
        ("ruinsOfAbundance", DungeonSprites.ruinsOfAbundanceLore),
        ("ruinsOfHope", DungeonSprites.ruinsOfHopeLore),
    ]

    private func pixels(_ draw: Draw) throws -> Data {
        var canvas = EggCanvas(size: 64)
        draw(0, &canvas)
        return try XCTUnwrap(canvas.image()?.dataProvider?.data as Data?)
    }

    func testEveryAlolaPlaceDrawsItsLoreScene() throws {
        for (key, draw) in scenes {
            let image = DungeonSprites.image(DungeonID(place: key))
            XCTAssertEqual(try XCTUnwrap(image?.dataProvider?.data as Data?), try pixels(draw), key)
            XCTAssertNotNil(DungeonSprites.trimmedImage(DungeonID(place: key)), key)
        }
    }

    func testTheTenScenesDiffer() throws {
        XCTAssertEqual(Set(try scenes.map { try pixels($0.1) }).count, scenes.count)
    }
}
