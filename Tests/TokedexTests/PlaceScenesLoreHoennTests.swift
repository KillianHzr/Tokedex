import XCTest
@testable import Tokedex

@MainActor
final class PlaceScenesLoreHoennTests: XCTestCase {
    private typealias Draw = @Sendable (Double, inout EggCanvas) -> Void

    private let scenes: [(String, DungeonID, Draw)] = [
        ("graniteCave", DungeonID(place: "graniteCave"), DungeonSprites.graniteCaveLore),
        ("route119", DungeonID(place: "route119"), DungeonSprites.route119Lore),
        ("weatherInstitute", DungeonID(place: "weatherInstitute"), DungeonSprites.weatherInstituteLore),
        ("mtPyre", DungeonID(place: "mtPyre"), DungeonSprites.mtPyreLore),
        ("meteorFalls", DungeonID(place: "meteorFalls"), DungeonSprites.meteorFallsLore),
        ("shoalCave", DungeonID(place: "shoalCave"), DungeonSprites.shoalCaveLore),
        ("mirageIsland", DungeonID(place: "mirageIsland"), DungeonSprites.mirageIslandLore),
        ("caveOfOrigin", DungeonID(place: "caveOfOrigin"), DungeonSprites.caveOfOriginLore),
        ("skyPillar", DungeonID(place: "skyPillar"), DungeonSprites.skyPillarLore),
        ("desertRuins", DungeonID(place: "desertRuins"), DungeonSprites.desertRuinsLore),
        ("islandCave", DungeonID(place: "islandCave"), DungeonSprites.islandCaveLore),
        ("ancientTomb", DungeonID(place: "ancientTomb"), DungeonSprites.ancientTombLore),
        ("southernIsland", DungeonID(place: "southernIsland"), DungeonSprites.southernIslandLore),
        ("birthIsland", DungeonID(place: "birthIsland"), DungeonSprites.birthIslandLore),
        ("farawayIsland", DungeonID(place: "farawayIsland"), DungeonSprites.farawayIslandLore),
        ("forina", DungeonID(place: "forina"), DungeonSprites.forinaLore),
        ("fusionLabHoenn", DungeonID(fusionLab: "hoenn"), DungeonSprites.devonCorporationLore),
    ]

    private func pixels(_ draw: Draw) throws -> Data {
        var canvas = EggCanvas(size: 64)
        draw(0, &canvas)
        return try XCTUnwrap(canvas.image()?.dataProvider?.data as Data?)
    }

    func testEveryHoennPlaceAndItsLabDrawItsLoreScene() throws {
        for (key, id, draw) in scenes {
            let image = DungeonSprites.image(id)
            XCTAssertEqual(try XCTUnwrap(image?.dataProvider?.data as Data?), try pixels(draw), key)
            XCTAssertNotNil(DungeonSprites.trimmedImage(id), key)
        }
    }

    func testTheSeventeenScenesDiffer() throws {
        XCTAssertEqual(Set(try scenes.map { try pixels($0.2) }).count, scenes.count)
    }
}
