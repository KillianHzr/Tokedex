import XCTest
@testable import Tokedex

/// Q48: each region's own ladder of tiers, and the challenges' doors (Q1, Q42).
@MainActor
final class TierLadderTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func graduate(_ id: Int) -> DexEntry {
        var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common, caughtAt: now)
        entry.id = "e\(id)"
        return entry
    }

    private func store(graduates: Int = 6, catalog: DungeonCatalogKind = .new,
                       prepare: (inout CompanionState) -> Void = { _ in }) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "d"
        st.claimedTodayTokensByProvider = ["test": 0]
        st.dex = [6, 9, 3, 25, 143, 130].prefix(graduates).map(graduate)
        st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
        st.dungeons.villainDay = DungeonProgress.challengePeriod(.daily, at: now)
        st.dungeons.catalog = catalog
        prepare(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("ladder-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { self.now }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    private func ladder(_ region: DungeonRegion, _ tier: DungeonTier, hidden: Bool = false) -> [DungeonID] {
        DungeonPlace.all.filter { $0.region == region && $0.tier == tier && $0.isHidden == hidden }.map { DungeonID(place: $0.id) }
    }

    private func won(_ ids: [DungeonID]) -> (inout CompanionState) -> Void {
        { st in for id in ids { st.dungeons.wins[id.rawValue] = 1 } }
    }

    private func unlocks(_ region: DungeonRegion, _ tier: DungeonTier) -> [DungeonUnlock] {
        DungeonCatalog.dungeon(ladder(region, tier)[0]).unlocks
    }

    func testEachRegionsFirstTierOpensWithSixGraduatesWhateverItsNumber() throws {
        let firsts: [DungeonRegion: DungeonTier] = [.kanto: .t1, .johto: .t1, .hoenn: .t1, .sinnoh: .t1, .unova: .t1,
                                                    .kalos: .t2, .alola: .t3, .galar: .t1, .hisui: .t1, .paldea: .t3]
        let six = try store(), five = try store(graduates: 5)
        for (region, tier) in firsts {
            for id in ladder(region, tier) {
                XCTAssertEqual(DungeonCatalog.dungeon(id).unlocks.filter { !$0.isOpenDays }, [.graduated(6)], "\(id.rawValue)")
                XCTAssertTrue(six.isDungeonOpen(id), id.rawValue)
                XCTAssertFalse(five.isDungeonOpen(id), id.rawValue)
            }
        }
    }

    func testATierOpensWhenEveryDungeonOfTheRegionsPreviousTierIsWon() throws {
        let t1 = ladder(.kanto, .t1), t2 = ladder(.kanto, .t2)
        XCTAssertGreaterThan(t1.count, 1)
        XCTAssertEqual(unlocks(.kanto, .t2), [.wonRegionTier(.kanto, .t1)])
        for id in t2 { XCTAssertFalse(try store().isDungeonOpen(id), id.rawValue) }
        for id in t2 { XCTAssertFalse(try store(prepare: won(Array(t1.dropLast()))).isDungeonOpen(id), id.rawValue) }
        for id in t2 { XCTAssertTrue(try store(prepare: won(t1)).isDungeonOpen(id), id.rawValue) }
    }

    func testAnotherRegionsTierDoesNotOpenIt() throws {
        let s = try store(prepare: won(ladder(.kanto, .t1)))
        for id in ladder(.johto, .t2) { XCTAssertFalse(s.isDungeonOpen(id), id.rawValue) }
        for id in ladder(.kanto, .t2) { XCTAssertTrue(s.isDungeonOpen(id), id.rawValue) }
    }

    func testATierWithNoDungeonInTheRegionIsSkipped() throws {
        XCTAssertEqual(unlocks(.galar, .t4), [.wonRegionTier(.galar, .t1)])
        XCTAssertEqual(unlocks(.kalos, .t3), [.wonRegionTier(.kalos, .t2)])
        XCTAssertEqual(unlocks(.alola, .t4), [.wonRegionTier(.alola, .t3)])
        let s = try store(prepare: won(ladder(.galar, .t1)))
        let unconditioned = ladder(.galar, .t4).filter { DungeonCatalog.dungeon($0).conditions.isEmpty }
        XCTAssertFalse(unconditioned.isEmpty)
        for id in unconditioned { XCTAssertTrue(s.isDungeonOpen(id), id.rawValue) }
        for id in unconditioned { XCTAssertFalse(try store().isDungeonOpen(id), id.rawValue) }
    }

    func testAHiddenPlaceDoesNotCountToCompleteATier() throws {
        let hidden = DungeonPlace.all.filter(\.isHidden)
        XCTAssertFalse(hidden.isEmpty)
        for place in hidden {
            let id = DungeonID(place: place.id)
            XCTAssertEqual(DungeonCatalog.dungeon(id).unlocks, [.graduated(6), .treasureMap], place.id)
            let others = ladder(place.region, place.tier)
            let s = try store(prepare: won(others))
            XCTAssertTrue(s.isMet(.wonRegionTier(place.region, place.tier)), place.id)
            if !others.isEmpty {
                XCTAssertFalse(try store(prepare: won([id])).isMet(.wonRegionTier(place.region, place.tier)), place.id)
            }
        }
    }

    func testAMixedPlaceCountsAtItsOwnTier() {
        let mixed = DungeonPlace.all.filter { !$0.midBosses.isEmpty }
        XCTAssertEqual(mixed.count, 5)
        for place in mixed {
            XCTAssertTrue([DungeonTier.t4, .t5].contains(place.tier), place.id)
            XCTAssertTrue(ladder(place.region, place.tier).contains(DungeonID(place: place.id)), place.id)
        }
    }

    func testOnlyV2WinsCount() throws {
        let legacyT1 = DungeonID.legacyIDs.filter { DungeonCatalog.dungeon($0).tier == .t1 && !$0.isOffTheTiers }
        let s = try store(prepare: won(legacyT1))
        for id in ladder(.kanto, .t2) { XCTAssertFalse(s.isDungeonOpen(id), id.rawValue) }
        XCTAssertFalse(s.isMet(.wonRegionTier(.kanto, .t1)))
    }

    func testAClosedPlaceSaysWhatOpensItInEveryLanguage() throws {
        let id = try XCTUnwrap(ladder(.kanto, .t2).first)
        let s = try store()
        XCTAssertEqual(s.unmetUnlocks(id), [.wonRegionTier(.kanto, .t1)])
        var lines = Set<String>()
        for language in AppLanguage.allCases {
            let l = L(language)
            let line = l.dungeonUnlock(.wonRegionTier(.kanto, .t1))
            XCTAssertTrue(line.contains("T1"), "\(language)")
            XCTAssertTrue(line.contains(l.regionName(.kanto)), "\(language)")
            XCTAssertFalse(line.contains("«"), "\(language)")
            lines.insert(line)
        }
        XCTAssertEqual(lines.count, AppLanguage.allCases.count)
        XCTAssertEqual(s.unlockLine(.wonRegionTier(.kanto, .t1)), s.l.dungeonUnlock(.wonRegionTier(.kanto, .t1)))
    }

    func testTheWholeUnlockSurvivesASave() throws {
        let data = try JSONEncoder().encode(DungeonUnlock.wonRegionTier(.alola, .t3))
        XCTAssertEqual(try JSONDecoder().decode(DungeonUnlock.self, from: data), .wonRegionTier(.alola, .t3))
    }

    // MARK: Challenges (Q1, Q42)

    private func v2Win(_ tier: DungeonTier) -> (inout CompanionState) -> Void {
        won([DungeonPlace.all.first { $0.tier == tier && !$0.isHidden }.map { DungeonID(place: $0.id) }!])
    }

    func testAV2PlayerWithNoV1WinOpensTheChallengesByAV2Win() throws {
        let fresh = try store()
        XCTAssertFalse(fresh.isDungeonOpen(.daily))
        XCTAssertFalse(fresh.isDungeonOpen(.weekly))
        let t2 = try store(prepare: v2Win(.t2))
        XCTAssertFalse(t2.isDungeonOpen(.daily))
        let t3 = try store(prepare: v2Win(.t3))
        XCTAssertTrue(t3.isDungeonOpen(.daily))
        XCTAssertFalse(t3.isDungeonOpen(.weekly))
        let t4 = try store(prepare: v2Win(.t4))
        XCTAssertTrue(t4.isDungeonOpen(.weekly))
    }

    func testAnyRegionOpensTheChallenges() throws {
        for region in DungeonRegion.allCases {
            guard let place = DungeonPlace.all.first(where: { $0.region == region && $0.tier == .t3 && !$0.isHidden }) else { continue }
            XCTAssertTrue(try store(prepare: won([DungeonID(place: place.id)])).isDungeonOpen(.daily), "\(region)")
        }
    }

    func testAPlayerMovedToV2KeepsAChallengeTheV1Opened() throws {
        let v1 = try store(catalog: .legacy) { $0.dungeons.wins["dragonsDen"] = 1 }
        let tier = DungeonCatalog.dungeon(DungeonID(rawValue: "dragonsDen")!).tier
        XCTAssertGreaterThanOrEqual(tier.rawValue, 3)
        let opened = try store(catalog: .new) { $0.dungeons.wins["dragonsDen"] = 1; $0.dungeons.wins[DungeonID.daily.rawValue] = 1 }
        XCTAssertTrue(opened.isDungeonOpen(.daily))
        XCTAssertTrue(v1.isDungeonOpen(.daily))
    }

    func testTheV1ChallengeDoorsAreUnchanged() throws {
        let v1T3 = DungeonID.legacyIDs.filter { DungeonCatalog.dungeon($0).tier == .t3 && !$0.isOffTheTiers }
        let v1T4 = DungeonID.legacyIDs.filter { DungeonCatalog.dungeon($0).tier == .t4 && !$0.isOffTheTiers }
        XCTAssertEqual(DungeonCatalog.dungeon(.daily).unlocks, [.wonTier(.t3)])
        XCTAssertEqual(DungeonCatalog.dungeon(.weekly).unlocks, [.wonTier(.t4)])
        XCTAssertTrue(try store(catalog: .legacy, prepare: won([v1T3[0]])).isDungeonOpen(.daily))
        XCTAssertFalse(try store(catalog: .legacy, prepare: won([v1T3[0]])).isDungeonOpen(.weekly))
        XCTAssertTrue(try store(catalog: .legacy, prepare: won([v1T4[0]])).isDungeonOpen(.weekly))
    }

    func testTheHideoutsStayOutOfTheLadder() throws {
        for team in VillainTeam.allCases {
            XCTAssertEqual(DungeonCatalog.dungeon(team.hideoutID).unlocks, [])
            XCTAssertFalse(try store().isDungeonOpen(team.hideoutID))
            let s = try store { $0.dungeons.stashes = [VillainStash(team: team, items: ["rareCandy": 3])] }
            XCTAssertTrue(s.isDungeonOpen(team.hideoutID), "\(team)")
        }
    }
}
