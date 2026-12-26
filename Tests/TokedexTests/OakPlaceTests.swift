import XCTest
@testable import Tokedex

private struct NoIndexProvider: PokeProviding {
    func line(baseSpeciesID: Int) async throws -> EvoLine {
        EvoLine(baseID: baseSpeciesID, tree: EvoNode(speciesID: baseSpeciesID, children: []), rarity: .common, names: [:])
    }
    func baseSpecies(id: Int) async throws -> BaseSpecies? { nil }
    func baseSpeciesIndex() async throws -> [BaseSpecies] { [] }
}

/// Prof. Oak's advice on the new dungeons (Q51, Q66): the order, the Key and the Map, and the Legacy Dungeons left alone.
@MainActor
final class OakPlaceTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private let hall = DungeonID(place: "hallOfOrigin")

    private func graduated(_ id: Int, rarity: Rarity = .common) -> DexEntry {
        var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: rarity, caughtAt: now)
        entry.id = "e\(id)"
        return entry
    }

    private var strong: [DexEntry] { [6, 9, 3, 25, 143, 130].map { graduated($0) } }
    private var sinnohWaters: [DexEntry] { [395, 400, 419, 457, 418, 456].map { graduated($0) } }

    private func place(_ id: String) -> DungeonID { DungeonID(place: id) }

    private func firstPlace(_ region: DungeonRegion, _ tier: DungeonTier) -> DungeonID {
        place(DungeonPlace.all.first { $0.region == region && $0.tier == tier && $0.isOnLadder }!.id)
    }

    private func won(below tier: DungeonTier) -> (inout CompanionState) -> Void {
        { st in
            for p in DungeonPlace.all where !p.isHidden && p.tier < tier { st.dungeons.wins["place.\(p.id)"] = 1 }
        }
    }

    private func store(dex: [DexEntry]? = nil, keys: Int = 0, maps: Int = 0, catalog: DungeonCatalogKind = .new,
                       prepare: (inout CompanionState) -> Void = { _ in }) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "d"
        st.claimedTodayTokensByProvider = ["test": 0]
        st.dex = dex ?? strong
        st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
        st.dungeons.catalog = catalog
        st.dungeons.villainDay = DungeonProgress.challengePeriod(.daily, at: now)
        st.inventory[ItemKind.legendaryKey.rawValue] = keys
        st.inventory[ItemKind.treasureMap.rawValue] = maps
        prepare(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("oak-place-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        let s = CompanionStore(provider: NoIndexProvider(), clock: { self.now }, fileURL: url, rng: SeededRNG(seed: 3),
                               difficulty: 0.1)
        s.oakComposeSearch = { $0.teams.first ?? [] }
        return s
    }

    private func settle(_ s: CompanionStore) async {
        while true {
            _ = s.oakDungeon
            let pending = s.oakSearchTasks.values.map { $0.task }
            guard !pending.isEmpty else { return }
            for task in pending { await task.value }
        }
    }

    private func advice(_ s: CompanionStore, odds: @escaping (DungeonID) -> Double) async -> OakDungeon? {
        s.oakWinOdds = { odds($0.dungeon.id) }
        await settle(s)
        return s.oakDungeon
    }

    // MARK: The first win

    func testTheFirstWinIsInTheRegionNearestToOpeningItsNextTier() async throws {
        let sinnoh = firstPlace(.sinnoh, .t1)
        let fresh = try store()
        var found = await advice(fresh) { _ in 1 }
        XCTAssertEqual(found?.id, sinnoh, "one left in Sinnoh, the Valley Windworks being off the ladder, and Sinnoh comes before Galar")
        XCTAssertEqual(found?.reason, .firstWin)

        let next = try store { $0.dungeons.wins[sinnoh.rawValue] = 1 }
        found = await advice(next) { _ in 1 }
        XCTAssertEqual(found?.id, firstPlace(.galar, .t1), "Galar has one place on its first tier")
    }

    func testARegionOnItsLastTierHasNothingToOpen() async throws {
        let s = try store { st in
            for p in DungeonPlace.all where p.region == .hisui && p.tier == .t1 { st.dungeons.wins["place.\(p.id)"] = 1 }
        }
        let found = await advice(s) { _ in 1 }
        let region = DungeonPlace.all.first { DungeonID(place: $0.id) == found?.id }?.region
        XCTAssertNotEqual(region, .hisui)
    }

    func testAPlaceUnderTheOddsLetsTheNextRegionHaveItsTurn() async throws {
        let s = try store()
        let found = await advice(s) { $0 == self.firstPlace(.sinnoh, .t1) ? 0.4 : 1 }
        XCTAssertEqual(found?.id, firstPlace(.galar, .t1))
    }

    // MARK: The key and the map

    func testAPlaceWithALegendaryIsAdvisedOnlyWithAKey() async throws {
        let johto = firstPlace(.johto, .t4)
        let without = try store(prepare: won(below: .t4))
        var found = await advice(without) { _ in 1 }
        XCTAssertEqual(found?.reason, .challenge, "no place of the fourth tier without a Key")
        XCTAssertNotEqual(found?.id.isPlace, true)

        let with = try store(dex: sinnohWaters, keys: 1, prepare: won(below: .t4))
        found = await advice(with) { _ in 1 }
        XCTAssertEqual(found?.id, johto, "Johto and Kalos have two places left, Johto comes first")
        XCTAssertEqual(found?.reason, .firstWin)
    }

    func testAHiddenPlaceNeedsAMapBesideTheKey() async throws {
        let faraway = place("farawayIsland")
        let prepare: (inout CompanionState) -> Void = {
            self.won(below: .t5)(&$0)
            $0.dungeons.battleForms = Set(BattleForms.all.map(\.key))
        }
        for (keys, maps, advised) in [(1, 0, false), (0, 1, false), (1, 1, true)] {
            let s = try store(keys: keys, maps: maps, prepare: prepare)
            let found = await advice(s) { $0 == faraway ? 1 : 0 }
            XCTAssertEqual(found?.id == faraway, advised, "\(keys) Key, \(maps) Map")
            if advised { XCTAssertEqual(found?.reason, .boss) }
        }
    }

    // MARK: The order

    func testAChallengeComesBeforeABoss() async throws {
        let target = firstPlace(.kanto, .t3)
        let s = try store(prepare: won(below: .t4))
        var found = await advice(s) { $0 == target || $0 == .daily ? 1 : 0 }
        XCTAssertEqual(found?.id, .daily)
        XCTAssertEqual(found?.reason, .challenge)

        let formsWon = try store { self.won(below: .t4)(&$0); $0.dungeons.battleForms = Set(BattleForms.all.map(\.key)) }
        found = await advice(formsWon) { $0 == target ? 1 : 0 }
        XCTAssertEqual(found?.id, target)
        XCTAssertEqual(found?.reason, .boss)
    }

    func testABossIsLookedForFromTheHighestTier() async throws {
        let t3 = firstPlace(.kanto, .t3), t4 = firstPlace(.kanto, .t4)
        let s = try store(dex: sinnohWaters, keys: 1) { self.won(below: .t5)(&$0); $0.dungeons.battleForms = Set(BattleForms.all.map(\.key)) }
        let found = await advice(s) { $0 == t3 || $0 == t4 ? 1 : 0 }
        XCTAssertEqual(found?.id, t4)
    }

    func testAPokemonToBeatForAConditionComesAfterTheBossesStillWanted() async throws {
        let spear = place("spearPillar")
        let dex = strong + [483, 484, 487].map { graduated($0, rarity: .legendary) }
        let prepare: (inout CompanionState) -> Void = {
            self.won(below: .t5)(&$0)
            $0.dungeons.battleForms = Set(BattleForms.all.map(\.key))
        }
        let s = try store(dex: dex, keys: 1, prepare: prepare)
        let found = await advice(s) { $0 == spear ? 1 : 0 }
        XCTAssertEqual(found?.id, spear, "Dialga and Palkia are caught, never beaten here")
        XCTAssertEqual(found?.reason, .condition(opens: hall))

        let wanted = try store(keys: 1, prepare: prepare)
        let boss = await advice(wanted) { $0 == spear ? 1 : 0 }
        XCTAssertEqual(boss?.reason, .boss)

        let beaten = try store(dex: dex, keys: 1) { st in
            prepare(&st)
            st.dungeons.bossesBeaten = Set([483, 484].map { DungeonProgress.bossKey(self.place("viridianForest"), $0) })
        }
        XCTAssertEqual(beaten.missingSpecies(hall), [487])
        let rest = await advice(beaten) { $0 == spear ? 1 : 0 }
        XCTAssertNil(rest, "Spear Pillar's bosses are beaten: Giratina is the one left")
    }

    func testTheHallOfOriginComesLastAtTenPercent() async throws {
        let keys = [483, 484, 487].map { DungeonProgress.bossKey(place("viridianForest"), $0) }
        let prepare: (inout CompanionState) -> Void = {
            self.won(below: .t5)(&$0)
            $0.dungeons.battleForms = Set(BattleForms.all.map(\.key))
            $0.dungeons.bossesBeaten = Set(keys)
        }
        let at = try store(dex: sinnohWaters, keys: 1, prepare: prepare)
        let found = await advice(at) { $0 == self.hall ? 0.1 : 0 }
        XCTAssertEqual(found?.id, hall)
        XCTAssertEqual(found?.reason, .hall)

        let under = try store(dex: sinnohWaters, keys: 1, prepare: prepare)
        let none = await advice(under) { $0 == self.hall ? 0.09 : 0 }
        XCTAssertNil(none)

        let noKey = try store(dex: sinnohWaters, prepare: prepare)
        let waits = await advice(noKey) { $0 == self.hall ? 1 : 0 }
        XCTAssertNil(waits, "Arceus is a legendary: it takes a Key")
    }

    // MARK: Each catalog its own

    func testTheLegacyDungeonsKeepTheirAdviceAndTheNewOnesAreNeverAdvisedToThem() async throws {
        let legacy = try store(catalog: .legacy)
        var found = await advice(legacy) { _ in 1 }
        XCTAssertEqual(found?.id, .viridianForest)
        XCTAssertEqual(found?.reason, .firstWin)

        let new = try store()
        found = await advice(new) { _ in 1 }
        XCTAssertEqual(found?.id.isPlace, true)
    }

    func testTheNewReasonIsExplainedInTheEightLanguages() {
        for language in AppLanguage.allCases {
            let text = L(language).oakDungeonCondition("X")
            XCTAssertTrue(text.contains("X"), "\(language)")
        }
    }
}
