import XCTest
@testable import Tokedex

/// A common line of three stages, or with `rare` a rare one, which takes several candies; and Ditto's.
private struct CandyProvider: PokeProviding {
    var rare = false
    private var rate: Int { rare ? 45 : 255 }
    func baseSpeciesIndex() async throws -> [BaseSpecies] { [BaseSpecies(id: rare ? 147 : 16, captureRate: rate)] }
    func baseSpecies(id: Int) async throws -> BaseSpecies? { BaseSpecies(id: id, captureRate: rate) }
    func line(baseSpeciesID id: Int) async throws -> EvoLine {
        if id == PokemonOdds.dittoSpeciesID {
            return EvoLine(baseID: id, tree: EvoNode(speciesID: id, children: []), rarity: .rare, names: [id: ["en": "Ditto"]])
        }
        if id == 147 {
            let last = EvoNode(speciesID: 149, children: [])
            return EvoLine(baseID: 147, tree: EvoNode(speciesID: 147, children: [EvoNode(speciesID: 148, children: [last])]),
                           rarity: .rare, names: [147: ["en": "D"], 148: ["en": "E"], 149: ["en": "F"]])
        }
        let last = EvoNode(speciesID: 18, children: [])
        return EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: [EvoNode(speciesID: 17, children: [last])]),
                       rarity: .common, names: [16: ["en": "A"], 17: ["en": "B"], 18: ["en": "C"]])
    }
}

private final class TestClock: @unchecked Sendable { var now = Date(timeIntervalSince1970: 1_798_545_600) }   // 2026-12-29

/// Candies used by themselves at each hatch, until none is left (Killian, 2026-12-29).
@MainActor
final class CandyChainTests: XCTestCase {
    private let clock = TestClock()

    private func file(_ edit: (inout CompanionState) -> Void) throws -> URL {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "2026-12-29"
        edit(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("candy-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return url
    }

    private func store(at url: URL, rare: Bool = false) -> CompanionStore {
        CompanionStore(provider: CandyProvider(rare: rare), clock: { [clock] in clock.now }, fileURL: url, rng: SeededRNG(seed: 7))
    }

    private func store(rare: Bool = false, _ edit: (inout CompanionState) -> Void) throws -> CompanionStore {
        store(at: try file(edit), rare: rare)
    }

    private func hatch(_ s: CompanionStore) async {
        clock.now += 60
        XCTAssertNil(s.state.active, "an egg")
        s.setEggUsageForTesting(s.eggHatchThreshold)
        await s.hatchIfNeeded()
    }

    private func tick(_ s: CompanionStore) {
        s.update(todayTokensByProvider: [:], todayDate: "2026-12-29", monthTotal: 0, burnTier: .idle,
                 limitWarning: false, hasUsageData: true)
    }

    /// The candies one Pokémon of the line needs from its hatch, by hand.
    private func needed(rare: Bool = false) async throws -> Int {
        let s = try store(rare: rare) { $0.inventory = ["rareCandy": 100] }
        await hatch(s)
        return s.maxRareCandyUseCount
    }

    func testEachHatchGraduatesUntilNoneIsLeft() async throws {
        let one = try await needed()
        XCTAssertGreaterThan(one, 0)
        let s = try store { $0.inventory = ["rareCandy": one * 2] }
        XCTAssertTrue(s.setCandyChain(.rareCandy, on: true))
        XCTAssertEqual(s.chainedCandies, [.rareCandy])

        await hatch(s)
        XCTAssertNil(s.state.active, "graduated as it hatched")
        XCTAssertEqual(s.state.dex.map(\.finalID), [18])
        XCTAssertEqual(s.itemCount(.rareCandy), one, "only what it needed")
        XCTAssertTrue(s.isCandyChained(.rareCandy))

        await hatch(s)
        XCTAssertEqual(s.state.dex.count, 2)
        XCTAssertEqual(s.itemCount(.rareCandy), 0)
        XCTAssertFalse(s.isCandyChained(.rareCandy), "none left: over")
    }

    func testSeveralCandiesAtOnceAndNothingLeftToPlayOnTheNextEgg() async throws {
        let one = try await needed(rare: true)
        XCTAssertGreaterThan(one, 1)
        let s = try store(rare: true) { $0.inventory = ["rareCandy": one + 5] }
        s.setCandyChain(.rareCandy, on: true)
        await hatch(s)
        XCTAssertEqual(s.state.dex.map(\.finalID), [149])
        XCTAssertEqual(s.itemCount(.rareCandy), 5)
        XCTAssertEqual(s.candyFeedbackAmount, 0)
        XCTAssertNil(s.celebration)
        XCTAssertNotNil(s.justGraduated, "the graduation is told")
    }

    /// Fewer than it needs: it gets them all the same, and the chain is over.
    func testTheLastOnesAreGivenEvenShort() async throws {
        let s = try store(rare: true) { $0.inventory = ["rareCandy": 2] }
        s.setCandyChain(.rareCandy, on: true)
        s.changeBag(.rareCandy, by: -1)
        XCTAssertTrue(s.isCandyChained(.rareCandy), "one left")
        await hatch(s)
        XCTAssertNotNil(s.state.active, "still raised")
        XCTAssertGreaterThan(s.state.active?.raising?.candiesUsed ?? 0, 0)
        XCTAssertEqual(s.itemCount(.rareCandy), 0)
        XCTAssertTrue(s.chainedCandies.isEmpty)
    }

    /// The Pokémon raised when it is turned on is left alone, whatever refreshes come.
    func testThePokemonRaisedNowIsLeftAlone() async throws {
        let s = try store { $0.inventory = ["rareCandy": 100] }
        await hatch(s)
        clock.now += 60
        s.setCandyChain(.rareCandy, on: true)
        tick(s)
        XCTAssertNotNil(s.state.active)
        XCTAssertEqual(s.itemCount(.rareCandy), 100)

        s.useRareCandy(count: .max)
        XCTAssertNil(s.state.active)
        await hatch(s)
        XCTAssertEqual(s.state.dex.count, 2, "the next one is fed")
    }

    func testStoppedItUsesNothing() async throws {
        let s = try store { $0.inventory = ["rareCandy": 100, "fusionCandy": 5] }
        s.setCandyChain(.rareCandy, on: true)
        s.setCandyChain(.fusionCandy, on: true)
        XCTAssertEqual(Set(s.chainedCandies), [.rareCandy, .fusionCandy])
        s.stopCandyChains()
        XCTAssertTrue(s.chainedCandies.isEmpty)
        await hatch(s)
        XCTAssertNotNil(s.state.active)
        XCTAssertEqual(s.itemCount(.rareCandy), 100)
    }

    /// Hatched while a team's dungeon paused the candies (its boss down, tokens grow the egg again): fed once it is back.
    func testOneHatchedDuringADungeonIsFedAfterIt() async throws {
        let team = [3, 6, 9, 25, 143, 130].map {   // six graduated open the forest, for Commons
            DexEntry(id: "t\($0)", baseID: $0, finalID: $0, chainOrder: [$0], rarity: .common, caughtAt: clock.now, nature: .hardy, profile: PokemonProfile.generate(seed: UInt64($0)))
        }
        let s = try store {
            $0.inventory = ["rareCandy": 100]
            $0.dex = team
        }
        s.setCandyChain(.rareCandy, on: true)
        XCTAssertTrue(s.startExpedition(.viridianForest, team: team.prefix(3).map(\.id)))
        await hatch(s)
        XCTAssertNotNil(s.state.active)
        XCTAssertEqual(s.itemCount(.rareCandy), 100, "paused")
        tick(s)
        XCTAssertEqual(s.itemCount(.rareCandy), 100, "still paused")
        s.abandonExpedition()
        tick(s)
        XCTAssertNil(s.state.active)
        XCTAssertLessThan(s.itemCount(.rareCandy), 100)
    }

    /// A disguised Ditto takes what reaches its reveal, then what Ditto needs.
    func testADisguisedDittoIsFedPastItsReveal() async throws {
        let s = try store {
            $0.inventory = ["rareCandy": 3000]
            $0.candyChains = ["rareCandy": self.clock.now]
            var mon = MonState(baseID: 16, pathIDs: [16], plannedPathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0,
                               rarity: .common, totalForms: 3, dittoDisguise: 16)
            mon.raising = RaisingRecord(hatchedAt: self.clock.now)
            $0.active = mon
        }
        for _ in 0..<300 where s.state.active != nil {
            tick(s)
            try? await Task.sleep(for: .milliseconds(5))
        }
        XCTAssertEqual(s.state.dex.map(\.finalID), [PokemonOdds.dittoSpeciesID])
    }

    /// A fusion takes Fusion Candies only, a Pokémon Rare Candies only.
    func testAFusionTakesItsOwnCandies() async throws {
        let s = try store {
            $0.inventory = ["rareCandy": 100, "fusionCandy": 100]
            $0.dex = (1...513).map { DexEntry(baseID: $0, finalID: $0, chainOrder: [$0], rarity: .common, caughtAt: self.clock.now) }
            $0.fusionsAnnounced = true
            $0.hatchMode = .fusion
            $0.eggIsFusion = true
        }
        s.setCandyChain(.rareCandy, on: true)
        await hatch(s)
        XCTAssertTrue(s.isRaisingFusion)
        XCTAssertEqual(s.itemCount(.rareCandy), 100)
        XCTAssertFalse(s.nextHatchTakes(.rareCandy), "said on hold: Home makes fusions")
        XCTAssertTrue(s.nextHatchTakes(.fusionCandy))
        s.setCandyChain(.rareCandy, on: false)
        s.useFusionCandy(count: .max)
        XCTAssertNil(s.state.active)

        let left = s.itemCount(.fusionCandy)
        s.setCandyChain(.fusionCandy, on: true)
        await hatch(s)
        XCTAssertEqual(s.state.graduatedFusions.count, 2)
        XCTAssertLessThan(s.itemCount(.fusionCandy), left)
        XCTAssertEqual(s.itemCount(.rareCandy), 100)
    }

    /// With both chains on, an egg of the Bag follows each graduation, and hatches fed.
    func testItWorksWithTheEggChain() async throws {
        let s = try store { $0.inventory = ["rareCandy": 100, "uncommonEgg": 2] }
        s.setCandyChain(.rareCandy, on: true)
        XCTAssertTrue(s.setEggChain(.item(.uncommonEgg)))
        await hatch(s)
        XCTAssertEqual(s.state.eggTier, .uncommon)
        XCTAssertEqual(s.itemCount(.uncommonEgg), 1)
    }

    func testItIsOfferedForSeveralCandiesOnlyAndKeptAcrossALaunch() throws {
        let url = try file { $0.inventory = ["rareCandy": 2, "fusionCandy": 1, "rareEgg": 4] }
        let s = store(at: url)
        XCTAssertFalse(s.setCandyChain(.fusionCandy, on: true), "one")
        XCTAssertFalse(s.setCandyChain(.rareEgg, on: true), "no candy")
        XCTAssertTrue(s.setCandyChain(.rareCandy, on: true))
        XCTAssertEqual(store(at: url).chainedCandies, [.rareCandy])

        // Sold to the merchant, the last one ends it.
        s.changeBag(.rareCandy, by: -2)
        XCTAssertTrue(s.chainedCandies.isEmpty)

        var st = CompanionState()
        st.inventory = ["rareCandy": 1, "rareEgg": 1]
        st.candyChains = ["rareCandy": clock.now, "fusionCandy": clock.now, "rareEgg": clock.now, "unknown": clock.now]
        XCTAssertEqual(Array(SaveTransfer.sanitized(st).candyChains.keys), ["rareCandy"])
    }
}
