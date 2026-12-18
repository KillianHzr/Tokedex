import XCTest
@testable import Tokedex

@MainActor
final class PlaceScenesLoreUnovaTests: XCTestCase {
    private typealias Draw = @Sendable (Double, inout EggCanvas) -> Void

    private let scenes: [(String, DungeonID, Draw)] = [
        ("relicCastle", DungeonID(place: "relicCastle"), DungeonSprites.relicCastleLore),
        ("desertResort", DungeonID(place: "desertResort"), DungeonSprites.desertResortLore),
        ("chargestoneCave", DungeonID(place: "chargestoneCave"), DungeonSprites.chargestoneCaveLore),
        ("celestialTower", DungeonID(place: "celestialTower"), DungeonSprites.celestialTowerLore),
        ("moorOfIcirrus", DungeonID(place: "moorOfIcirrus"), DungeonSprites.moorOfIcirrusLore),
        ("dragonspiralTower", DungeonID(place: "dragonspiralTower"), DungeonSprites.dragonspiralTowerLore),
        ("giantChasm", DungeonID(place: "giantChasm"), DungeonSprites.giantChasmLore),
        ("mistraltonCave", DungeonID(place: "mistraltonCave"), DungeonSprites.mistraltonCaveLore),
        ("victoryRoadUnova", DungeonID(place: "victoryRoadUnova"), DungeonSprites.victoryRoadUnovaLore),
        ("pinwheelForest", DungeonID(place: "pinwheelForest"), DungeonSprites.pinwheelForestLore),
        ("abundantShrine", DungeonID(place: "abundantShrine"), DungeonSprites.abundantShrineLore),
        ("libertyGarden", DungeonID(place: "libertyGarden"), DungeonSprites.libertyGardenLore),
        ("fusionLabUnova", DungeonID(fusionLab: "unova"), DungeonSprites.p2LaboratoryLore),
    ]

    private func pixels(_ draw: Draw) throws -> Data {
        var canvas = EggCanvas(size: 64)
        draw(0, &canvas)
        return try XCTUnwrap(canvas.image()?.dataProvider?.data as Data?)
    }

    func testEveryUnovaPlaceAndItsLabDrawItsLoreScene() throws {
        for (key, id, draw) in scenes {
            let image = DungeonSprites.image(id)
            XCTAssertEqual(try XCTUnwrap(image?.dataProvider?.data as Data?), try pixels(draw), key)
            XCTAssertNotNil(DungeonSprites.trimmedImage(id), key)
        }
    }

    func testTheThirteenScenesDiffer() throws {
        XCTAssertEqual(Set(try scenes.map { try pixels($0.2) }).count, scenes.count)
    }
}
