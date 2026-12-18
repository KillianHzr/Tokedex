import XCTest
@testable import Tokedex

@MainActor
final class PlaceScenesLoreKalosTests: XCTestCase {
    private typealias Draw = @Sendable (Double, inout EggCanvas) -> Void

    private let scenes: [(String, DungeonID, Draw)] = [
        ("towerOfMastery", DungeonID(place: "towerOfMastery"), DungeonSprites.towerOfMasteryLore),
        ("glitteringCave", DungeonID(place: "glitteringCave"), DungeonSprites.glitteringCaveLore),
        ("pokemonVillage", DungeonID(place: "pokemonVillage"), DungeonSprites.pokemonVillageLore),
        ("frostCavern", DungeonID(place: "frostCavern"), DungeonSprites.frostCavernLore),
        ("terminusCave", DungeonID(place: "terminusCave"), DungeonSprites.terminusCaveLore),
        ("teamFlareSecretHq", DungeonID(place: "teamFlareSecretHq"), DungeonSprites.teamFlareSecretHqLore),
        ("lumioseCity", DungeonID(place: "lumioseCity"), DungeonSprites.lumioseCityLore),
    ]

    private func pixels(_ draw: Draw) throws -> Data {
        var canvas = EggCanvas(size: 64)
        draw(0, &canvas)
        return try XCTUnwrap(canvas.image()?.dataProvider?.data as Data?)
    }

    func testEveryKalosPlaceDrawsItsLoreScene() throws {
        for (key, id, draw) in scenes {
            let image = DungeonSprites.image(id)
            XCTAssertEqual(try XCTUnwrap(image?.dataProvider?.data as Data?), try pixels(draw), key)
            XCTAssertNotNil(DungeonSprites.trimmedImage(id), key)
        }
    }

    func testTheSevenScenesDiffer() throws {
        XCTAssertEqual(Set(try scenes.map { try pixels($0.2) }).count, scenes.count)
    }
}
