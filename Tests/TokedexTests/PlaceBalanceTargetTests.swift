import XCTest
@testable import Tokedex

/// Q156 and Q160 in short: 60 runs of `ZZPlaceBalanceSim`'s campaign on one place per tier, with the margin 60 runs call for.
final class PlaceBalanceTargetTests: XCTestCase {
    func testAPlaceIsHardOnArrivalAndWonOnceTheNextTierIsOpen() {
        let places: [(id: String, arrival: Int, after: Int, target: Double)] = [
            ("alabasterIcelands", 6, 30, 0.9), ("ironIsland", 12, 60, 0.9), ("mtSilver", 30, 120, 0.85), ("lakeValor", 60, 200, 0.8),
        ]
        for place in places {
            let dungeon = DungeonCatalog.dungeon(DungeonID(place: place.id))
            func composer(_ graduates: Int) -> Double {
                PlaceBalance.measure(dungeon, runs: 60, dex: PlaceBalance.drawnDex(graduates, draw: 2)).composer
            }
            let after = composer(place.after)
            XCTAssertGreaterThanOrEqual(after, place.target - 0.1, place.id)
            XCTAssertLessThanOrEqual(composer(place.arrival), after - 0.1, place.id)
        }
    }

    func testComposeForMeWinsInTheFusionDungeons() {
        for lab in ["kanto", "unova"] {
            let dungeon = DungeonCatalog.dungeon(DungeonID(fusionLab: lab))
            let result = PlaceBalance.measure(dungeon, runs: 60, dex: PlaceBalance.referenceDex(for: dungeon.tier))
            XCTAssertGreaterThanOrEqual(result.composer, 0.8, lab)
        }
    }
}
