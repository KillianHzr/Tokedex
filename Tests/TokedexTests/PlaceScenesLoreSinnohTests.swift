import XCTest
@testable import Tokedex

@MainActor
final class PlaceScenesLoreSinnohTests: XCTestCase {
    private typealias Draw = @Sendable (Double, inout EggCanvas) -> Void

    private let scenes: [(String, DungeonID, Draw)] = [
        ("valleyWindworks", DungeonID(place: "valleyWindworks"), DungeonSprites.valleyWindworksLore),
        ("oldChateau", DungeonID(place: "oldChateau"), DungeonSprites.oldChateauLore),
        ("waywardCave", DungeonID(place: "waywardCave"), DungeonSprites.waywardCaveLore),
        ("pastoriaGreatMarsh", DungeonID(place: "pastoriaGreatMarsh"), DungeonSprites.pastoriaGreatMarshLore),
        ("ironIsland", DungeonID(place: "ironIsland"), DungeonSprites.ironIslandLore),
        ("solaceonRuins", DungeonID(place: "solaceonRuins"), DungeonSprites.solaceonRuinsLore),
        ("spearPillar", DungeonID(place: "spearPillar"), DungeonSprites.spearPillarLore),
        ("turnbackCave", DungeonID(place: "turnbackCave"), DungeonSprites.turnbackCaveLore),
        ("lakeAcuity", DungeonID(place: "lakeAcuity"), DungeonSprites.lakeAcuityLore),
        ("lakeVerity", DungeonID(place: "lakeVerity"), DungeonSprites.lakeVerityLore),
        ("lakeValor", DungeonID(place: "lakeValor"), DungeonSprites.lakeValorLore),
        ("starkMountain", DungeonID(place: "starkMountain"), DungeonSprites.starkMountainLore),
        ("snowpointTemple", DungeonID(place: "snowpointTemple"), DungeonSprites.snowpointTempleLore),
        ("fullmoonIsland", DungeonID(place: "fullmoonIsland"), DungeonSprites.fullmoonIslandLore),
        ("newmoonIsland", DungeonID(place: "newmoonIsland"), DungeonSprites.newmoonIslandLore),
        ("flowerParadise", DungeonID(place: "flowerParadise"), DungeonSprites.flowerParadiseLore),
        ("hallOfOrigin", DungeonID(place: "hallOfOrigin"), DungeonSprites.hallOfOriginLore),
        ("fusionLabSinnoh", DungeonID(fusionLab: "sinnoh"), DungeonSprites.rowanLabLore),
    ]

    private func pixels(_ draw: Draw) throws -> Data {
        var canvas = EggCanvas(size: 64)
        draw(0, &canvas)
        return try XCTUnwrap(canvas.image()?.dataProvider?.data as Data?)
    }

    func testEverySinnohPlaceAndItsLabDrawItsLoreScene() throws {
        for (key, id, draw) in scenes {
            let image = DungeonSprites.image(id)
            XCTAssertEqual(try XCTUnwrap(image?.dataProvider?.data as Data?), try pixels(draw), key)
            XCTAssertNotNil(DungeonSprites.trimmedImage(id), key)
        }
    }

    func testTheEighteenScenesDiffer() throws {
        XCTAssertEqual(Set(try scenes.map { try pixels($0.2) }).count, scenes.count)
    }

    func testTheLegacyDungeonsKeepTheHallOfOriginScene() throws {
        for id in [DungeonID.hallOfOrigin, .weekly] {
            let image = DungeonSprites.image(id)
            XCTAssertEqual(try XCTUnwrap(image?.dataProvider?.data as Data?), try pixels(DungeonSprites.hallOfOrigin), id.rawValue)
        }
    }
}
