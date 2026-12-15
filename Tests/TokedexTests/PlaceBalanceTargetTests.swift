import XCTest
@testable import Tokedex

/// Q67 in short: 60 runs of `ZZPlaceBalanceSim`'s campaign on four places, with the margin 60 runs call for.
final class PlaceBalanceTargetTests: XCTestCase {
    func testComposeForMeWinsWhereTheBossesWereHardest() {
        for id in ["relicCastle", "splitDecisionRuins"] {
            let result = PlaceBalance.measure(DungeonCatalog.dungeon(DungeonID(place: id)), runs: 60)
            XCTAssertGreaterThanOrEqual(result.composer, 0.8, id)
        }
    }

    func testTheStrongestTeamKeptAsItIsLosesWhereTheTypesCount() {
        for id in ["asadoDesert", "thriftyMegamartAbandonedSite"] {
            let result = PlaceBalance.measure(DungeonCatalog.dungeon(DungeonID(place: id)), runs: 60)
            XCTAssertLessThanOrEqual(result.fixed, 0.75, id)
            XCTAssertGreaterThanOrEqual(result.composer, 0.8, id)
        }
    }

    func testComposeForMeWinsInTheFusionDungeons() {
        for lab in ["kanto", "unova"] {
            let result = PlaceBalance.measure(DungeonCatalog.dungeon(DungeonID(fusionLab: lab)), runs: 60)
            XCTAssertGreaterThanOrEqual(result.composer, 0.8, lab)
        }
    }
}
