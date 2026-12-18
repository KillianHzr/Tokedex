import XCTest
@testable import Tokedex

@MainActor
final class PlaceScenesLoreJohtoTests: XCTestCase {
    private typealias Draw = @Sendable (Double, inout EggCanvas) -> Void

    private let scenes: [(String, DungeonID, Draw)] = [
        ("sproutTower", DungeonID(place: "sproutTower"), DungeonSprites.sproutTowerLore),
        ("slowpokeWell", DungeonID(place: "slowpokeWell"), DungeonSprites.slowpokeWellLore),
        ("unionCave", DungeonID(place: "unionCave"), DungeonSprites.unionCaveLore),
        ("ruinsOfAlph", DungeonID(place: "ruinsOfAlph"), DungeonSprites.ruinsOfAlphLore),
        ("nationalPark", DungeonID(place: "nationalPark"), DungeonSprites.nationalParkLore),
        ("route36", DungeonID(place: "route36"), DungeonSprites.route36Lore),
        ("lakeOfRage", DungeonID(place: "lakeOfRage"), DungeonSprites.lakeOfRageLore),
        ("dragonsDen", DungeonID(place: "dragonsDen"), DungeonSprites.dragonsDenLore),
        ("mtMortar", DungeonID(place: "mtMortar"), DungeonSprites.mtMortarLore),
        ("mtSilver", DungeonID(place: "mtSilver"), DungeonSprites.mtSilverLore),
        ("ilexForest", DungeonID(place: "ilexForest"), DungeonSprites.ilexForestLore),
        ("burnedTower", DungeonID(place: "burnedTower"), DungeonSprites.burnedTowerLore),
        ("bellTower", DungeonID(place: "bellTower"), DungeonSprites.bellTowerLore),
        ("whirlIslands", DungeonID(place: "whirlIslands"), DungeonSprites.whirlIslandsLore),
        ("fusionLabJohto", DungeonID(fusionLab: "johto"), DungeonSprites.elmLabLore),
    ]

    private func pixels(_ draw: Draw) throws -> Data {
        var canvas = EggCanvas(size: 64)
        draw(0, &canvas)
        return try XCTUnwrap(canvas.image()?.dataProvider?.data as Data?)
    }

    func testEveryJohtoPlaceAndItsLabDrawItsLoreScene() throws {
        for (key, id, draw) in scenes {
            let image = DungeonSprites.image(id)
            XCTAssertEqual(try XCTUnwrap(image?.dataProvider?.data as Data?), try pixels(draw), key)
            XCTAssertNotNil(DungeonSprites.trimmedImage(id), key)
        }
    }

    func testTheFifteenScenesDiffer() throws {
        XCTAssertEqual(Set(try scenes.map { try pixels($0.2) }).count, scenes.count)
    }

    func testTheLegacyDungeonsKeepTheirOwnScene() throws {
        for (id, draw) in [(DungeonID.dragonsDen, DungeonSprites.dragonsDen as Draw), (.ruinsOfAlph, DungeonSprites.ruinsOfAlph)] {
            let image = DungeonSprites.image(id)
            var canvas = EggCanvas(size: 64)
            draw(DungeonSprites.still(id), &canvas)
            XCTAssertEqual(try XCTUnwrap(image?.dataProvider?.data as Data?),
                           try XCTUnwrap(canvas.image()?.dataProvider?.data as Data?), id.rawValue)
        }
    }
}
