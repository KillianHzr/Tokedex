import XCTest
@testable import Tokedex

@MainActor
final class PlaceScenesLorePaldeaTests: XCTestCase {
    private typealias Draw = @Sendable (Double, inout EggCanvas) -> Void

    private let scenes: [(String, Draw)] = [
        ("casseroyaLake", DungeonSprites.casseroyaLakeLore),
        ("asadoDesert", DungeonSprites.asadoDesertLore),
        ("areaZero", DungeonSprites.areaZeroLore),
        ("areaZeroUnderdepths", DungeonSprites.areaZeroUnderdepthsLore),
        ("grasswitherShrine", DungeonSprites.grasswitherShrineLore),
        ("icerendShrine", DungeonSprites.icerendShrineLore),
        ("groundblightShrine", DungeonSprites.groundblightShrineLore),
        ("firescourgeShrine", DungeonSprites.firescourgeShrineLore),
        ("dreadedDen", DungeonSprites.dreadedDenLore),
        ("paradiseBarrens", DungeonSprites.paradiseBarrensLore),
        ("wistfulFields", DungeonSprites.wistfulFieldsLore),
        ("oniMountain", DungeonSprites.oniMountainLore),
        ("loyaltyPlaza", DungeonSprites.loyaltyPlazaLore),
    ]

    private func pixels(_ draw: Draw) throws -> Data {
        var canvas = EggCanvas(size: 64)
        draw(0, &canvas)
        return try XCTUnwrap(canvas.image()?.dataProvider?.data as Data?)
    }

    func testEveryPaldeaPlaceDrawsItsLoreScene() throws {
        for (key, draw) in scenes {
            let image = DungeonSprites.image(DungeonID(place: key))
            XCTAssertEqual(try XCTUnwrap(image?.dataProvider?.data as Data?), try pixels(draw), key)
            XCTAssertNotNil(DungeonSprites.trimmedImage(DungeonID(place: key)), key)
        }
    }

    func testTheThirteenScenesDiffer() throws {
        XCTAssertEqual(Set(try scenes.map { try pixels($0.1) }).count, scenes.count)
    }
}
