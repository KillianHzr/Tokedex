import XCTest
@testable import Tokedex

private struct ChainProvider: PokeProviding {
    func baseSpeciesIndex() async throws -> [BaseSpecies] { [BaseSpecies(id: 16, captureRate: 255)] }
    func baseSpecies(id: Int) async throws -> BaseSpecies? { BaseSpecies(id: id, captureRate: 255) }
    func line(baseSpeciesID id: Int) async throws -> EvoLine {
        EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []), rarity: .common, names: [:])
    }
}

/// A dungeon explored several times in a row by the same team (Killian, 2026-12-30).
@MainActor
final class DungeonChainTests: XCTestCase {
    private var now = Date(timeIntervalSince1970: 1_798_632_000)
    private var total = 0

    private func graduated(_ id: Int) -> DexEntry {
        var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common, caughtAt: now)
        entry.id = "e\(id)"
        return entry
    }

    private let team = ["e6", "e9", "e3"]
    private var cost: Int { DungeonTier.t1.cost(difficulty: 0.1) }

    private func file(_ prepare: (inout CompanionState) -> Void = { _ in }) throws -> URL {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "d"
        st.claimedTodayTokensByProvider = ["test": 0]
        st.dex = [6, 9, 3, 25, 143, 130].map(graduated)
        st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
        // The day's thieves already came: they would rob a run's return.
        st.dungeons.villainDay = DungeonProgress.challengePeriod(.daily, at: now)
        prepare(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("chain-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return url
    }

    private func store(at url: URL, defaults: UserDefaults = .standard, seed: UInt64 = 3) -> CompanionStore {
        CompanionStore(provider: ChainProvider(), clock: { self.now }, fileURL: url, rng: SeededRNG(seed: seed), defaults: defaults,
                       difficulty: 0.1)
    }

    private func store(_ prepare: (inout CompanionState) -> Void = { _ in }) throws -> CompanionStore { store(at: try file(prepare)) }

    private func credit(_ s: CompanionStore, _ tokens: Int) {
        total += tokens
        s.update(todayTokensByProvider: ["test": total], todayDate: "d", monthTotal: 0, burnTier: .idle,
                 limitWarning: false, hasUsageData: true)
    }

    /// Walks until `done` expeditions of the chain ended, or it is over.
    private func walk(_ s: CompanionStore, until done: Int) {
        for _ in 0..<400 where s.runningDungeonChain.map({ $0.done < done }) == true { credit(s, cost / 10) }
    }

    func testTheTeamSetsOffAgainUntilTheCountIsReached() throws {
        let s = try store()
        XCTAssertTrue(s.startDungeonChain(.viridianForest, team: team, times: 3))
        XCTAssertEqual(s.runningDungeonChain?.current, 1)
        let candies = s.itemCount(.rareCandy)

        walk(s, until: 1)
        XCTAssertEqual(s.runningDungeonChain?.current, 2)
        XCTAssertEqual(s.expedition?.team.map(\.entryID), team, "the same team")
        XCTAssertNil(s.dungeonProgress.lastResult, "no return to close in between")
        XCTAssertFalse(s.dungeonNeedsAttention)

        walk(s, until: 3)
        XCTAssertNil(s.expedition)
        XCTAssertNil(s.runningDungeonChain)
        let chain = try XCTUnwrap(s.endedDungeonChain)
        XCTAssertEqual(chain.done, 3)
        XCTAssertEqual(s.dungeonProgress.history.count, 3)
        XCTAssertEqual(chain.won, s.dungeonProgress.wins(.viridianForest))
        XCTAssertEqual(chain.tokens, s.dungeonProgress.history.reduce(0) { $0 + $1.tokens })
        XCTAssertGreaterThan(chain.lootCount, 0)
        XCTAssertEqual(chain.loot.eggs.count, s.dungeonProgress.eggs.count, "what the Bag received")
        // Beside those the tokens used gave.
        XCTAssertEqual(s.itemCount(.rareCandy), candies + chain.loot.candies + s.state.tokenCandiesEarned)
        s.markDungeonChainRead()
        XCTAssertNil(s.dungeonChain)
    }

    /// One reading may bring more tokens than a dungeon takes (the app opened after hours): the next one walks them, and
    /// the Pokémon raised grows only once the last is over.
    func testTheTokensLeftWalkTheNextDungeon() throws {
        let s = try store()
        s.startDungeonChain(.viridianForest, team: team, times: 3)
        credit(s, s.dungeonCost(.viridianForest) * 3 / 2)
        XCTAssertEqual(s.runningDungeonChain?.done, 1)
        XCTAssertGreaterThan(s.expedition?.tokensIn ?? 0, 0)
        XCTAssertEqual(s.state.active?.usedAtStage, 0)
        credit(s, s.dungeonCost(.viridianForest) * 3)
        XCTAssertEqual(s.endedDungeonChain?.done, 3)
        XCTAssertGreaterThan((s.state.active?.usedAtStage ?? 0) + s.state.dex.count - 6, 0, "the rest grows it")
    }

    func testStoppedTheOneUnderWayIsTheLast() throws {
        let s = try store()
        s.startDungeonChain(.viridianForest, team: team, times: 10)
        walk(s, until: 1)
        s.setDungeonChainStopping(true)
        XCTAssertNotNil(s.expedition, "it goes on")
        s.setDungeonChainStopping(false)
        walk(s, until: 2)
        XCTAssertNotNil(s.runningDungeonChain, "taken back")
        s.setDungeonChainStopping(true)
        walk(s, until: 3)
        XCTAssertNil(s.expedition)
        XCTAssertEqual(s.endedDungeonChain?.done, 3)
        XCTAssertNotNil(s.dungeonProgress.lastResult, "the last one's return is shown")
    }

    func testLeavingTheDungeonEndsTheChain() throws {
        let s = try store()
        s.startDungeonChain(.viridianForest, team: team, times: 10)
        s.abandonExpedition()
        XCTAssertNil(s.expedition)
        XCTAssertNil(s.dungeonChain, "a single expedition: its own return tells it")

        s.startDungeonChain(.viridianForest, team: team, times: 10)
        walk(s, until: 1)
        s.abandonExpedition()
        XCTAssertNil(s.expedition)
        XCTAssertEqual(s.endedDungeonChain?.done, 2)
        XCTAssertEqual(s.endedDungeonChain?.isLost, false, "left, not lost")
    }

    /// Spent, and slower than any wild Pokémon: the team falls at its next battle.
    private func weaken(_ s: CompanionStore) {
        s.changeDungeons { progress in
            for i in progress.expedition?.team.indices ?? 0..<0 {
                progress.expedition?.team[i].spec.hp = 1
                for stat in [\BattleStats.defense, \.specialDefense, \.speed] { progress.expedition?.team[i].spec.stats[keyPath: stat] = 1 }
            }
        }
    }

    /// Killian, 2026-12-30: "ça doit arrêter la boucle si on perd un donjon".
    func testADefeatStopsIt() throws {
        let s = try store()
        s.startDungeonChain(.viridianForest, team: team, times: 10)
        walk(s, until: 1)
        XCTAssertEqual(s.runningDungeonChain?.won, 1)
        weaken(s)
        walk(s, until: 2)
        XCTAssertNil(s.expedition)
        let chain = try XCTUnwrap(s.endedDungeonChain)
        XCTAssertTrue(chain.isLost)
        XCTAssertEqual([chain.done, chain.won], [2, 1])
        XCTAssertEqual(s.dungeonProgress.lastResult?.won, false, "its return is shown")

        // At the first one, that return tells it all.
        s.startDungeonChain(.viridianForest, team: team, times: 10)
        weaken(s)
        walk(s, until: 1)
        XCTAssertNil(s.expedition)
        XCTAssertNil(s.dungeonChain)
    }

    /// Nobody is there to answer: the team goes on without the heal, the wallet untouched.
    func testTheEmergencyHealNeverHoldsAChain() throws {
        let s = try store { $0.usedSinceInstall = 1_000_000_000 }
        s.startDungeonChain(.viridianForest, team: team, times: 2)
        s.changeDungeons { $0.expedition?.phase = .awaitingHeal(price: 1) }
        let spent = s.state.spentTokens
        credit(s, 1)
        XCTAssertTrue(s.growthPaused, "walking again")
        XCTAssertEqual(s.state.spentTokens, spent)
    }

    /// Offered in the middle of a reading: the rest of its tokens still walks the dungeons, none grows the Pokémon.
    func testAHealOfferedOnTheWayLosesNoTokens() throws {
        var offered = 0
        for seed in UInt64(1)...12 {
            total = 0
            let s = store(at: try file(), seed: seed)
            s.startDungeonChain(.viridianForest, team: team, times: 99)
            s.changeDungeons { progress in   // hurt enough for the offer at the first floor's end
                for i in progress.expedition?.team.indices ?? 0..<0 {
                    let full = progress.expedition?.team[i].spec.stats.hp ?? 10
                    progress.expedition?.team[i].spec.hp = max(1, full / 6)
                }
            }
            let tokens = s.dungeonCost(.viridianForest) * 9 / 10
            credit(s, tokens)
            guard let expedition = s.expedition else { continue }   // lost without the heal: the chain is over
            if expedition.healOffered { offered += 1 }
            XCTAssertEqual(s.dungeonProgress.budget?.dungeonTokens, tokens, "seed \(seed)")
            XCTAssertEqual(s.state.active?.usedAtStage, 0, "seed \(seed)")
            XCTAssertTrue(s.growthPaused)
        }
        XCTAssertGreaterThan(offered, 0)
    }

    /// The return that told it is hidden by the next departure: the chain keeps what a victory opened.
    func testTheDungeonsOpenedOnTheWayAreTold() throws {
        let s = try store { $0.dungeons.wins["diglettsCave"] = 1 }
        s.startDungeonChain(.viridianForest, team: team, times: 3)
        walk(s, until: 3)
        let chain = try XCTUnwrap(s.endedDungeonChain)
        XCTAssertGreaterThan(chain.won, 0)
        XCTAssertEqual(Set(chain.unlocked), [.mtMoon, .mtEmber])
        XCTAssertEqual(s.dungeonProgress.lastResult?.unlocked, [])
    }

    /// The JSON this build writes, as it is: a chain under way outlives an update that adds or drops a field.
    func testASavedChainIsReadBack() throws {
        let saved = #"{"dungeon":"victoryRoad","team":["a","b"],"total":20,"done":3,"won":2,"later":{"x":1},"loot":"damaged"}"#
        let chain = try JSONDecoder().decode(DungeonChain.self, from: Data(saved.utf8))
        XCTAssertEqual(chain, DungeonChain(dungeon: .victoryRoad, team: ["a", "b"], total: 20, done: 3, won: 2))
    }

    func testWhereItIsOffered() throws {
        let s = try store {
            for id in DungeonID.allCases where !id.isChallenge { $0.dungeons.wins[id.rawValue] = 1 }
            $0.inventory = ["legendaryKey": 2, "treasureMap": 3]
        }
        XCTAssertEqual(s.maxDungeonChain(.victoryRoad), DungeonChain.maxCount)
        XCTAssertEqual(s.maxDungeonChain(.seafoamIslands), 2, "a key each time")
        for id in [DungeonID.daily, .weekly, .ruinsOfAlph, .aquaHideout] { XCTAssertEqual(s.maxDungeonChain(id), 1, id.rawValue) }

        XCTAssertTrue(s.startDungeonChain(.viridianForest, team: team, times: 1))
        XCTAssertNil(s.dungeonChain, "once is no chain")
    }

    /// The Legacy Dungeons close with the expedition under way: the chain ends there, the player on the new dungeons.
    func testTheLegacyDungeonsClosingEndsIt() throws {
        let s = try store()
        s.startDungeonChain(.viridianForest, team: team, times: 5)
        walk(s, until: 1)
        XCTAssertNotNil(s.runningDungeonChain)
        now = DungeonCatalog.date(of: DungeonCatalog.legacyClosing).addingTimeInterval(3_600)
        walk(s, until: 2)
        XCTAssertNil(s.expedition)
        XCTAssertEqual(s.endedDungeonChain?.done, 2)
        XCTAssertEqual(s.endedDungeonChain?.isLost, false)
        XCTAssertEqual(s.dungeonCatalog, .new)
        XCTAssertNotNil(s.dungeonProgress.lastResult, "its return is still to read")
        XCTAssertFalse(s.canEnter(.viridianForest))
    }

    /// The opening day changes nothing to a chain under way in a Legacy Dungeon.
    func testTheNewDungeonsOpeningLetsItGoOn() throws {
        let s = try store()
        s.startDungeonChain(.viridianForest, team: team, times: 5)
        now = DungeonCatalog.date(of: DungeonCatalog.opening).addingTimeInterval(3_600)
        walk(s, until: 2)
        XCTAssertEqual(s.runningDungeonChain?.done, 2)
        XCTAssertEqual(s.dungeonCatalog, .legacy)
    }

    /// The team can no longer go: the chain ends with what it brought.
    func testATeamThatCannotGoEndsIt() throws {
        let s = try store()
        s.startDungeonChain(.viridianForest, team: team, times: 5)
        walk(s, until: 1)
        s.changeDungeons { $0.chain = DungeonChain(dungeon: .viridianForest, team: ["gone", "e9", "e3"], total: 5, done: 1, won: 1) }
        walk(s, until: 2)
        XCTAssertNil(s.expedition)
        XCTAssertEqual(s.endedDungeonChain?.done, 2)
    }

    func testItGoesOnAcrossALaunch() throws {
        let url = try file()
        let s = store(at: url)
        s.startDungeonChain(.viridianForest, team: team, times: 4, keepsMasterBall: true)
        let back = store(at: url)
        XCTAssertEqual(back.runningDungeonChain, s.runningDungeonChain)
        XCTAssertEqual(back.runningDungeonChain?.keepsMasterBall, true)
        walk(back, until: 1)
        XCTAssertEqual(back.expedition?.keepsMasterBall, true)

        // Its expedition gone, nothing would set the next one off: over.
        var st = back.state
        st.dungeons.expedition = nil
        XCTAssertNil(SaveTransfer.sanitized(st).dungeons.chain)
        st.dungeons.chain?.done = 3
        st.dungeons.chain?.total = 5_000
        let clean = SaveTransfer.sanitized(st).dungeons.chain
        XCTAssertEqual(clean?.isOver, true)
        XCTAssertEqual(clean?.total, DungeonChain.maxCount)
    }

    /// A step that crashed the app would crash it again: the chain ends with its expedition.
    func testACrashEndsIt() throws {
        let suite = "chain-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        addTeardownBlock { defaults.removePersistentDomain(forName: suite) }
        let url = try file()
        let s = store(at: url, defaults: defaults)
        s.startDungeonChain(.viridianForest, team: team, times: 4)
        defaults.set(true, forKey: CompanionStore.stepInFlightKey)
        let back = store(at: url, defaults: defaults)
        XCTAssertNil(back.expedition)
        XCTAssertNil(back.runningDungeonChain)
    }
}
