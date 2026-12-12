import XCTest
@testable import Tokedex

/// The new dungeons' medals (Q44), one per region, and what the Legacy Dungeons' medals pay at the passage (Q17).
@MainActor
final class RegionMedalTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_790_000_000)

    private func store(_ dungeons: String = "{}", claimed: [String] = []) -> CompanionStore {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("region-medal-\(UUID().uuidString).json")
        let ledger = claimed.map { "\"\($0)\"" }.joined(separator: ",")
        try? Data(#"{"installBaselineSet":true,"claimedAchievements":[\#(ledger)],"dungeons":\#(dungeons)}"#.utf8).write(to: file)
        addTeardownBlock { try? FileManager.default.removeItem(at: file) }
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { self.now }, fileURL: file, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    private func newStore(beaten keys: [String]) -> CompanionStore {
        store(#"{"catalog":"new","bossesBeaten":[\#(keys.map { "\"\($0)\"" }.joined(separator: ","))]}"#)
    }

    private func legacyStore(won ids: [DungeonID], claimed: [String] = []) -> CompanionStore {
        let wins = ids.map { "\"\($0.rawValue)\":1" }.joined(separator: ",")
        return store(#"{"catalog":"legacy","wins":{\#(wins)}}"#, claimed: claimed)
    }

    private func key(_ place: DungeonPlace, _ species: Int) -> String { "place.\(place.id):\(species)" }

    private func counted(_ region: DungeonRegion) -> [DungeonPlace] { DungeonPlace.all.filter { $0.region == region && !$0.isHidden } }

    func testThereIsOneMedalPerRegionAndOneStepPerListedPlaceThenTheRegion() {
        XCTAssertEqual(DungeonRegion.allCases.map { DungeonMedals.medal($0).dungeonRegion }, DungeonRegion.allCases)
        for region in DungeonRegion.allCases {
            let goals = DungeonMedals.medal(region).regionGoals ?? []
            XCTAssertEqual(goals.count, counted(region).count + 1, region.rawValue)
        }
        XCTAssertEqual(DungeonMedals.places(.hoenn).count, DungeonPlace.all.filter { $0.region == .hoenn }.count - 3,
                       "the three event islands stay out")
    }

    func testAPlaceStepIsTickedByOneOfItsBossesAndTheRegionByAllOfThem() throws {
        let kanto = counted(.kanto)
        let first = try XCTUnwrap(kanto.first)
        let s = newStore(beaten: [key(first, first.bosses[0])])
        let tiers = s.regionTiers(.kantoMedal)
        XCTAssertEqual(tiers.map(\.isReady), [true] + Array(repeating: false, count: kanto.count))

        let all = newStore(beaten: kanto.map { key($0, $0.bosses[0]) })
        XCTAssertTrue(all.regionTiers(.kantoMedal).allSatisfy(\.isReady))
        XCTAssertTrue(newStore(beaten: []).regionTiers(.kantoMedal).allSatisfy { !$0.isReady })
    }

    func testAMidBossBeatenCountsLikeABoss() throws {
        let plant = try XCTUnwrap(DungeonPlace.all.first { $0.id == "powerPlant" })
        let step = try XCTUnwrap(DungeonMedals.places(.kanto).firstIndex { $0.id == "powerPlant" }) + 1
        let s = newStore(beaten: [key(plant, 100)])
        XCTAssertTrue(s.regionTiers(.kantoMedal)[step - 1].isReady)
    }

    func testABossBeatenInAnotherPlaceDoesNotTick() throws {
        let kanto = counted(.kanto)
        let other = try XCTUnwrap(DungeonPlace.all.first { $0.region == .johto })
        let s = newStore(beaten: [key(other, other.bosses[0]), "viridianForest:25"])
        XCTAssertTrue(s.regionTiers(.kantoMedal).prefix(kanto.count).allSatisfy { !$0.isReady })
    }

    func testClaimingPaysABallOrACapsuleByTierThenAnEggOrAGoldCapsuleNeverAKey() throws {
        let kanto = counted(.kanto)
        let s = newStore(beaten: kanto.map { key($0, $0.bosses[0]) })
        let before = s.state.inventory
        XCTAssertTrue(s.claimAchievement(.kantoMedal))
        var expected: [String: Int] = [:]
        for place in kanto {
            for reward in DungeonMedals.rewards(place.tier, step: 1) { expected[reward.kind.rawValue, default: 0] += reward.count }
        }
        let top = try XCTUnwrap(kanto.map(\.tier).max())
        for reward in DungeonMedals.rewards(top, step: DungeonMedals.dungeons(top).count + 1) {
            expected[reward.kind.rawValue, default: 0] += reward.count
        }
        let gained = s.state.inventory.compactMap { item in
            item.value > (before[item.key] ?? 0) ? (item.key, item.value - (before[item.key] ?? 0)) : nil
        }
        XCTAssertEqual(Dictionary(uniqueKeysWithValues: gained), expected)
        XCTAssertEqual(s.itemCount(.legendaryKey), 0)
        XCTAssertTrue(s.isClaimed(.kantoMedal))
        XCTAssertFalse(s.claimAchievement(.kantoMedal), "claimed once")
    }

    func testTheMedalsShownFollowThePlayersCatalog() {
        let v2 = newStore(beaten: [])
        let shown2 = v2.achievementItems(in: .legendaryArtifacts)
        XCTAssertTrue(DungeonRegion.allCases.allSatisfy { shown2.contains(DungeonMedals.medal($0)) })
        XCTAssertFalse(shown2.contains(.discoveryMedal))
        XCTAssertTrue(v2.regionTiers(.discoveryMedal).isEmpty)

        let v1 = legacyStore(won: [.viridianForest])
        let shown1 = v1.achievementItems(in: .legendaryArtifacts)
        XCTAssertTrue(shown1.contains(.discoveryMedal))
        XCTAssertFalse(shown1.contains(.kantoMedal))
        XCTAssertTrue(v1.regionTiers(.kantoMedal).isEmpty)
        XCTAssertEqual(v1.regionTiers(.discoveryMedal).filter(\.isReady).count, 1)
    }

    func testTheCountsIgnoreTheMedalsOfTheOtherCatalog() {
        let v2 = newStore(beaten: [])
        let regional = DungeonRegion.allCases.map { DungeonMedals.places($0).count + 1 }.reduce(0, +)
        let withMedals = v2.achievementTally(in: .legendaryArtifacts).total
        let v1 = legacyStore(won: [])
        XCTAssertEqual(withMedals - regional, v1.achievementTally(in: .legendaryArtifacts).total - 16)
    }

    // MARK: Paying the Legacy Dungeons' medals (Q17)

    func testLeavingPaysEveryWonUnclaimedStepOnceAndSkipsTheClaimedOnes() {
        let s = legacyStore(won: [.viridianForest, .diglettsCave, .mtMoon], claimed: ["discoveryMedal@1"])
        XCTAssertTrue(s.canLeaveLegacy)
        s.leaveLegacyDungeons()
        XCTAssertEqual(s.dungeonCatalog, .new)
        XCTAssertEqual(s.itemCount(.greatBall), 1, "Diglett's Cave only; the Viridian Forest was claimed")
        XCTAssertEqual(s.itemCount(.pokemonEgg), 1, "the whole T1")
        XCTAssertEqual(s.itemCount(.ultraBall), 1, "Mt. Moon")
        XCTAssertEqual(s.itemCount(.uncommonEgg), 0, "T2 is not whole")
        s.payOutLegacyMedals()
        XCTAssertEqual(s.itemCount(.greatBall), 1, "once")
        XCTAssertEqual(s.itemCount(.pokemonEgg), 1)
    }

    func testThePaymentIsRecordedAsClaimed() {
        let s = legacyStore(won: [.viridianForest])
        s.payOutLegacyMedals()
        XCTAssertEqual(s.itemCount(.greatBall), 1)
        XCTAssertTrue(s.state.claimedAchievements.contains("discoveryMedal@1"))
    }
}
