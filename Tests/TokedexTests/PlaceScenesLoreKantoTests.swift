import XCTest
@testable import Tokedex

@MainActor
final class PlaceScenesLoreKantoTests: XCTestCase {
    private typealias Draw = @Sendable (Double, inout EggCanvas) -> Void

    private let scenes: [(String, DungeonID, Draw)] = [
        ("viridianForest", DungeonID(place: "viridianForest"), DungeonSprites.viridianForestLore),
        ("diglettsCave", DungeonID(place: "diglettsCave"), DungeonSprites.diglettsCaveLore),
        ("routes12And16", DungeonID(place: "routes12And16"), DungeonSprites.routes12And16Lore),
        ("safariZone", DungeonID(place: "safariZone"), DungeonSprites.safariZoneLore),
        ("powerPlant", DungeonID(place: "powerPlant"), DungeonSprites.powerPlantLore),
        ("pokemonTower", DungeonID(place: "pokemonTower"), DungeonSprites.pokemonTowerLore),
        ("silphCo", DungeonID(place: "silphCo"), DungeonSprites.silphCoLore),
        ("celadonGameCorner", DungeonID(place: "celadonGameCorner"), DungeonSprites.celadonGameCornerLore),
        ("pewterMuseumOfScience", DungeonID(place: "pewterMuseumOfScience"), DungeonSprites.pewterMuseumOfScienceLore),
        ("fightingDojo", DungeonID(place: "fightingDojo"), DungeonSprites.fightingDojoLore),
        ("mtMoon", DungeonID(place: "mtMoon"), DungeonSprites.mtMoonLore),
        ("ceruleanCave", DungeonID(place: "ceruleanCave"), DungeonSprites.ceruleanCaveLore),
        ("seafoamIslands", DungeonID(place: "seafoamIslands"), DungeonSprites.seafoamIslandsLore),
        ("victoryRoadKanto", DungeonID(place: "victoryRoadKanto"), DungeonSprites.victoryRoadKantoLore),
        ("fusionLabKanto", DungeonID(fusionLab: "kanto"), DungeonSprites.cinnabarLabLore),
    ]

    private func pixels(_ draw: Draw, at t: Double = 0) throws -> Data {
        var canvas = EggCanvas(size: 64)
        draw(t, &canvas)
        return try XCTUnwrap(canvas.image()?.dataProvider?.data as Data?)
    }

    func testEveryKantoPlaceAndItsLabDrawItsLoreScene() throws {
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
        let legacy: [(DungeonID, Draw)] = [
            (.viridianForest, DungeonSprites.viridianForest), (.diglettsCave, DungeonSprites.diglettsCave),
            (.mtMoon, DungeonSprites.mtMoon), (.pokemonTower, DungeonSprites.pokemonTower),
            (.powerPlant, DungeonSprites.powerPlant), (.seafoamIslands, DungeonSprites.seafoamIslands),
            (.ceruleanCave, DungeonSprites.ceruleanCave), (.victoryRoad, DungeonSprites.victoryRoad),
            (.cinnabarLab, DungeonSprites.cinnabarLab),
        ]
        for (id, draw) in legacy {
            let image = DungeonSprites.image(id)
            XCTAssertEqual(try XCTUnwrap(image?.dataProvider?.data as Data?),
                           try pixels(draw, at: DungeonSprites.still(id)), id.rawValue)
        }
    }
}
