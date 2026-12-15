import XCTest
@testable import Tokedex

final class PlaceDifficultyTests: XCTestCase {
    func testAStepMovesTheTiersFoesAndLeavesTheLegacyOnesAlone() {
        XCTAssertEqual(DungeonCatalog.dungeon(.viridianForest).foeStep, 0)
        var place = DungeonCatalog.places[0]
        place.foeStep = 3
        XCTAssertEqual(place.foeLevels(85...95), 94...100)
        XCTAssertEqual(place.foeIVFloor(10), 22)
        XCTAssertEqual(place.foeCount(3), 4)
        place.foeStep = -3
        XCTAssertEqual(place.foeLevels(85...95), 76...86)
        XCTAssertEqual(place.foeCount(1), 1)
        XCTAssertEqual(PlaceDifficulty.step(of: "ancientTomb"), -1)
    }

    func testAStepMovesABossByItsLevelAndIVsOnly() throws {
        var random = BattleRandom(seed: 5)
        let boss = ExpeditionBoss(speciesID: 150, form: nil, isShiny: false)
        let plain = try XCTUnwrap(ExpeditionEngine.bossSpec(boss, tier: .t4, random: &random))
        random = BattleRandom(seed: 5)
        let eased = try XCTUnwrap(ExpeditionEngine.bossSpec(boss, tier: .t4, step: -4, random: &random))
        XCTAssertEqual(plain.level, 100)
        XCTAssertEqual(eased.level, 88)
        XCTAssertLessThan(eased.stats.attack, plain.stats.attack)
    }

    func testTheFusionDungeonsReadTheirStepByTheirOwnID() {
        XCTAssertEqual(PlaceDifficulty.step(of: "kanto"), 0)
        for lab in DungeonCatalog.fusionLabs {
            XCTAssertEqual(lab.foeStep, PlaceDifficulty.step(of: lab.id.rawValue), lab.id.rawValue)
        }
        XCTAssertTrue(DungeonCatalog.fusionLabs.contains { $0.foeStep != 0 })
    }
}
