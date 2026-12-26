import XCTest
@testable import Tokedex

/// The Cinnabar Laboratory, the first Fusion Dungeon of the new catalog (F1 to F17).
@MainActor
final class FusionLabTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private let eve = DungeonCatalog.date(of: DungeonCatalog.opening).addingTimeInterval(-60)
    private let lab = DungeonID(fusionLab: "kanto")
    private let birds = [144, 145, 146, 150, 151]

    private func graduated(_ id: Int) -> DexEntry {
        var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common, caughtAt: now)
        entry.id = "e\(id)"
        return entry
    }

    private func store(at date: Date? = nil, species: Int = 513, fusion: Bool = true, catalog: DungeonCatalogKind? = .new,
                       prepare: (inout CompanionState) -> Void = { _ in }) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "d"
        st.claimedTodayTokensByProvider = ["test": 0]
        st.dex = Array(Set([6, 9, 3, 25, 143, 130] + Array(1...species))).sorted().map(graduated)
        if fusion {
            st.graduatedFusions = FusionLabDoor.graduated(FusionLabDoor.six, at: now)
            FusionLabDoor.winTier4(.kanto, &st)
        }
        st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
        st.dungeons.villainDay = DungeonProgress.challengePeriod(.daily, at: now)
        st.dungeons.catalog = catalog
        st.inventory = [ItemKind.legendaryKey.rawValue: 3, ItemKind.masterBall.rawValue: 3]
        prepare(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("fusionlab-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        let clock = date ?? now
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { clock }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    private func team(hpFactor: Double = 40, statFactor: Double = 3) -> [ExpeditionMember] {
        [248, 384, 150, 445, 149, 376].enumerated().compactMap { i, species in
            BattlerSpec.make(id: "m\(i)", speciesID: species, level: 100, hpFactor: hpFactor, statFactor: statFactor)
                .map { ExpeditionMember(entryID: "m\(i)", spec: $0) }
        }
    }

    private func started(seed: UInt64 = 9) -> (Expedition, ExpeditionContext) {
        let dungeon = DungeonCatalog.dungeon(lab)
        let context = ExpeditionContext(tier: dungeon.tier, shinyDenominator: 64, now: now)
        return (ExpeditionEngine.start(dungeon: dungeon, team: team(), rules: [], teamSize: 6, seed: seed,
                                       cost: dungeon.floors * 1000, berries: [:], revives: [:], context: context), context)
    }

    private func walk(_ e: inout Expedition, _ context: ExpeditionContext) {
        for _ in 0..<(e.floors * 3) {
            if case .capture = e.phase { return }
            if e.isOver { return }
            ExpeditionEngine.feed(&e, tokens: e.floorCost, context: context)
            if case .awaitingHeal = e.phase { ExpeditionEngine.answerHeal(&e, paid: false, context: context) }
        }
    }

    // MARK: Identity

    func testItsIdentifierIsItsOwnAndStillDecodes() throws {
        XCTAssertEqual(lab.rawValue, "fusionLab.kanto")
        XCTAssertNotEqual(lab, DungeonID.cinnabarLab)
        XCTAssertTrue(lab.isFusionLab)
        XCTAssertFalse(lab.isPlace)
        XCTAssertTrue(lab.fusesItsPokemon)
        XCTAssertTrue(lab.isOffTheTiers)
        XCTAssertFalse(DungeonID.cinnabarLab.isFusionLab)
        XCTAssertTrue(DungeonID.allCases.contains(lab))
        XCTAssertEqual(Set(DungeonID.allCases).count, DungeonID.allCases.count)
        XCTAssertEqual(try JSONDecoder().decode(DungeonID.self, from: Data(#""fusionLab.kanto""#.utf8)), lab)
        XCTAssertNil(DungeonID(rawValue: "fusionLab.nowhere"))
        XCTAssertEqual(DungeonCatalog.places.count, 116, "the generated table stays the places'")
        XCTAssertFalse(DungeonCatalog.places.contains { $0.id == lab })
        XCTAssertTrue(DungeonCatalog.all.contains { $0.id == lab })
    }

    func testItsNameIsTheLaboratoryInFrenchAndTheLabsOfTheLegacyOneIsUntouched() {
        XCTAssertEqual(DungeonCatalog.dungeon(lab).name(L(.fr)), "Laboratoire de Cramois'Île")
        XCTAssertEqual(DungeonCatalog.dungeon(.cinnabarLab).name(L(.fr)), "Labo de Cramois'Île")
        for language in AppLanguage.allCases { XCTAssertFalse(DungeonCatalog.dungeon(lab).name(L(language)).isEmpty) }
    }

    // MARK: The dungeon

    func testItIsAT5OfSixAndFifteenFloorsAndOneKey() throws {
        let dungeon = DungeonCatalog.dungeon(lab)
        XCTAssertEqual(dungeon.tier, .t5)
        XCTAssertEqual(dungeon.teamSize, 6)
        XCTAssertEqual(dungeon.floors, 15)
        XCTAssertTrue(dungeon.secrets.isEmpty)
        XCTAssertTrue(dungeon.midBosses.isEmpty)
        XCTAssertTrue(dungeon.conditions.isEmpty)
        XCTAssertEqual(dungeon.region, .kanto)
        XCTAssertEqual(dungeon.cost(difficulty: 0.1), DungeonTier.t5.cost(difficulty: 0.1))
        let s = try store()
        XCTAssertEqual(s.keysToEnter(lab), 1)
        XCTAssertEqual(s.teamRules(lab).size, 6)
        XCTAssertEqual(s.mapsToEnter(lab), 0)
    }

    func testItsWildPokemonAreKantoSpeciesKnownToInfiniteFusionAndItsBossesTheFiveLegendaries() {
        let dungeon = DungeonCatalog.dungeon(lab)
        XCTAssertEqual(dungeon.bosses, birds)
        XCTAssertTrue(dungeon.bossForms.isEmpty)
        XCTAssertFalse(dungeon.wild.isEmpty)
        for species in dungeon.wild {
            XCTAssertTrue(FusionCatalog.contains(species), "\(species)")
            XCTAssertEqual(SpeciesInfo.all[species]?.generation, 1, "\(species)")
            XCTAssertNotEqual(SpeciesInfo.all[species]?.isLegendary, true, "\(species)")
            XCTAssertNotEqual(SpeciesInfo.lineRarity(of: species), .legendary, "\(species)")
        }
        XCTAssertTrue(dungeon.wild.contains(25))
        XCTAssertFalse(dungeon.wild.contains(152), "a Johto species")
        XCTAssertTrue((100...146).contains(dungeon.wild.count), "\(dungeon.wild.count)")
    }

    func testItsBossFusesTwoDifferentOnesAndItsFoesAreFusions() throws {
        var heads = Set<Int>()
        for seed in 0..<80 {
            let (e, _) = started(seed: UInt64(seed))
            let fusion = try XCTUnwrap(e.boss.fusion, "\(seed)")
            XCTAssertNotEqual(fusion.head, fusion.body)
            XCTAssertTrue(birds.contains(fusion.head) && birds.contains(fusion.body))
            XCTAssertNil(e.boss.form)
            heads.insert(fusion.head)
        }
        XCTAssertEqual(heads, Set(birds))
        let dungeon = DungeonCatalog.dungeon(lab)
        var random = BattleRandom(seed: 5)
        let foes = ExpeditionEngine.drawFoes(count: 4, kind: .wild, dungeon: dungeon, tier: .t5,
                                             context: ExpeditionContext(tier: .t5, shinyDenominator: 64, now: now), random: &random)
        XCTAssertFalse(foes.isEmpty)
        for foe in foes {
            let fusion = try XCTUnwrap(foe.fusion)
            XCTAssertTrue(dungeon.wild.contains(fusion.head) && dungeon.wild.contains(fusion.body))
        }
    }

    func testItsChestsAreTheLabsAndItsCandiesAreAT5s() {
        XCTAssertEqual(CompanionStore.victoryExtraOdds(.t5, dungeon: lab).first { $0.item == .superSplicers }?.percent, 30)
        for id in [nil, DungeonID.cinnabarLab] {
            XCTAssertFalse(CompanionStore.victoryExtraOdds(.t5, dungeon: id).contains { $0.item == .superSplicers })
        }
        let eggs = ExpeditionEngine.chestEggOdds(.t5, dungeon: lab)
        XCTAssertEqual(eggs.map(\.egg), [.legendaryFusionEgg, .rareFusionEgg])
        XCTAssertEqual(eggs.map(\.perMille), ExpeditionEngine.chestEggOdds(.t5, dungeon: nil).map(\.perMille))
        XCTAssertEqual(ExpeditionEngine.candyRange(DungeonCatalog.dungeon(lab).tier), ExpeditionEngine.candyRange(.t5))
    }

    func testAFusionDungeonsPageShowsItsOwnChests() {
        for id in FusionLab.all.map({ DungeonID(fusionLab: $0.id) }) {
            XCTAssertEqual(DungeonDetailScreen.chestItems(DungeonCatalog.dungeon(id)),
                           [.maxRevive, .ultraBall, .sitrusBerry, .revive, .dnaReverser], id.rawValue)
        }
        XCTAssertEqual(DungeonDetailScreen.chestItems(DungeonCatalog.dungeon(.cinnabarLab)),
                       [.fusionCandy, .uncommonFusionEgg, .rareFusionEgg, .superSplicers, .dnaReverser, .sitrusBerry, .maxRevive, .revive])
        XCTAssertEqual(DungeonDetailScreen.chestItems(DungeonCatalog.dungeon(.hallOfOrigin)),
                       [.maxRevive, .ultraBall, .sitrusBerry, .silverCapsule, .goldCapsule, .mint])
    }

    func testItHasTheLabsScene() {
        XCTAssertEqual(DungeonCatalog.dungeon(lab).scene.still, DungeonCatalog.dungeon(.cinnabarLab).scene.still)
        XCTAssertNotNil(DungeonSprites.trimmedImage(lab))
    }

    // MARK: Showing and opening

    func testNothingShowsBeforeTheOpeningDay() throws {
        let s = try store(at: eve, catalog: nil)
        XCTAssertTrue(s.fusionsOpen)
        XCTAssertEqual(s.dungeonCatalog, .legacy)
        XCTAssertFalse(s.isListed(lab))
        XCTAssertFalse(s.canEnter(lab))
        XCTAssertFalse(DungeonCatalog.listed(in: .kanto, store: s).contains(lab))
        XCTAssertFalse(DungeonID.allCases.filter(s.isListed).contains(lab))
    }

    func testItStaysHiddenOnTheLegacyDungeonsAfterTheOpening() throws {
        let s = try store(catalog: .legacy)
        XCTAssertFalse(s.isListed(lab))
        XCTAssertFalse(s.canEnter(lab))
        XCTAssertFalse(lab.isIn(.legacy))
        XCTAssertTrue(lab.isIn(.new))
    }

    func testItIsHiddenWhileFusionsAreClosedThenListedUnderKanto() throws {
        let closed = try store(species: 512, fusion: false)
        XCTAssertFalse(closed.fusionsOpen)
        XCTAssertFalse(closed.isListed(lab))
        XCTAssertFalse(DungeonCatalog.listed(in: .kanto, store: closed).contains(lab))
        let open = try store(fusion: false)
        XCTAssertTrue(open.fusionsOpen)
        XCTAssertTrue(open.isListed(lab))
        XCTAssertTrue(DungeonCatalog.listed(in: .kanto, store: open).contains(lab))
        for region in DungeonRegion.allCases where region != .kanto {
            XCTAssertFalse(DungeonCatalog.listed(in: region, store: open).contains(lab), "\(region)")
        }
    }

    func testItOpensOnceItsRegionsTier4IsWonAndSixDifferentFusionsGraduated() throws {
        let six = FusionLabDoor.six
        let tier4 = "Finir tous les donjons T4 de Kanto", count = "6 fusions différentes diplômées"
        func unmet(_ keys: [FusionKey], won region: DungeonRegion?) throws -> [String] {
            let s = try store(fusion: false) {
                $0.graduatedFusions = FusionLabDoor.graduated(keys, at: self.now)
                if let region { FusionLabDoor.winTier4(region, &$0) }
            }
            XCTAssertEqual(s.isDungeonOpen(lab), s.unmetUnlocks(lab).isEmpty)
            XCTAssertEqual(s.canEnter(lab), s.unmetUnlocks(lab).isEmpty)
            return s.unmetUnlocks(lab).map(L(.fr).dungeonUnlock)
        }
        XCTAssertEqual(try unmet([], won: nil), [tier4, count])
        XCTAssertEqual(try unmet(six, won: nil), [tier4])
        XCTAssertEqual(try unmet(six, won: .johto), [tier4])
        XCTAssertEqual(try unmet(Array(six.prefix(5)), won: .kanto), [count])
        XCTAssertEqual(try unmet(six.prefix(5) + [six[0]], won: .kanto), [count], "the same fusion twice makes no team")
        XCTAssertEqual(try unmet(six, won: .kanto), [])
        XCTAssertEqual(try unmet(six.prefix(5) + [FusionKey(head: 4, body: 1)], won: .kanto), [], "a reversed fusion is another one")
    }

    func testItStaysOpenOnceWon() throws {
        let s = try store(fusion: false) { $0.dungeons.wins[self.lab.rawValue] = 1 }
        XCTAssertTrue(s.isDungeonOpen(lab))
    }

    func testItNeedsAKeyAndTheTier5Cost() throws {
        let none = try store { $0.inventory[ItemKind.legendaryKey.rawValue] = 0 }
        XCTAssertFalse(none.canEnter(lab))
        let s = try store()
        XCTAssertTrue(s.startExpedition(lab, team: s.graduatedFusionIDs))
        XCTAssertEqual(s.itemCount(.legendaryKey), 2)
        XCTAssertEqual(s.expedition?.cost, s.dungeonCost(lab))
        XCTAssertEqual(s.expedition?.floors, 15)
        XCTAssertNotNil(s.expedition?.boss.fusion)
    }

    // MARK: Fusions only (F27)

    func testOnlyFusionsGoIn() throws {
        let s = try store()
        let fusions = s.graduatedFusionIDs
        let species = s.state.dex.prefix(6).map(\.id)
        XCTAssertFalse(s.startExpedition(lab, team: species))
        XCTAssertFalse(s.startExpedition(lab, team: Array(fusions.prefix(5)) + species.prefix(1)))
        XCTAssertEqual(s.itemCount(.legendaryKey), 3)
        XCTAssertTrue(s.startExpedition(lab, team: fusions))
    }

    func testTheTeamScreenRefusesAPokemonAndTheSearchFindsTheSixFusions() throws {
        let s = try store()
        let (size, rules) = s.teamRules(lab)
        for entry in s.dungeonCandidates {
            let refusal = TeamCandidateList.refusal(entry, rules: rules, teamRegion: nil, picked: false)
            XCTAssertEqual(refusal.map(L(.fr).dungeonRule), entry.fusion == nil ? "Fusions seulement" : nil, entry.id)
        }
        let pool = s.dungeonCandidates.compactMap { entry in
            DungeonTeamBuilder.spec(for: entry).map { (candidate: DungeonCandidate(entry), spec: $0) }
        }
        let start = DungeonTeamBuilder.searchStart(pool, dungeon: DungeonCatalog.dungeon(lab), size: size, rules: rules)
        XCTAssertFalse(start.teams.isEmpty)
        for team in start.teams { XCTAssertEqual(Set(team.map(\.candidate.entryID)), Set(s.graduatedFusionIDs)) }
    }

    func testTheCardTellsTheRuleOnceOpen() throws {
        let s = try store()
        s.setLanguage(.fr)
        XCTAssertEqual(DungeonCard.teamLine(lab, locked: false, store: s), "6 Pokémon · Fusions seulement")
        XCTAssertEqual(DungeonCard.teamLine(lab, locked: true, store: s), "6 Pokémon", "a closed card tells what opens it")
        XCTAssertEqual(DungeonCard.teamLine(.cinnabarLab, locked: false, store: s), "6 Pokémon")
    }

    // MARK: Off the ladder, the medal and the lists

    func testItCountsForNoLadderNoMedalNoAdviceAndNoSource() throws {
        for region in DungeonRegion.allCases {
            XCTAssertFalse(DungeonMedals.places(region).contains { DungeonID(place: $0.id) == lab })
        }
        let won = try store { $0.dungeons.wins[self.lab.rawValue] = 3 }
        for region in DungeonRegion.allCases {
            for tier in DungeonTier.allCases {
                let unlock = DungeonUnlock.wonRegionTier(region, tier)
                XCTAssertEqual(won.isMet(unlock), try store().isMet(unlock), "\(region) \(tier)")
            }
        }
        XCTAssertEqual(won.state.dungeons.wins(lab), 3)
        XCTAssertFalse(DungeonCatalog.all.filter { $0.id != lab && $0.tier == .t5 && !$0.id.isFusionLab }.isEmpty)
        for species in birds {
            if case .dungeon(let id) = CompanionStore.source(of: species, in: .new) { XCTAssertNotEqual(id, lab, "\(species)") }
            if case .dungeon(let id) = CompanionStore.source(of: species, in: .legacy) { XCTAssertNotEqual(id, lab, "\(species)") }
        }
        XCTAssertNotEqual(try store().oakPlaceDungeon?.id, lab)
    }

    func testItsVictoryOpensNoChallenge() throws {
        let fresh = try store()
        XCTAssertFalse(fresh.isMet(.wonTier(.t5)))
        let won = try store { $0.dungeons.wins[self.lab.rawValue] = 1 }
        XCTAssertFalse(won.isMet(.wonTier(.t5)), "a fused boss counts only in its own dungeon")
    }

    // MARK: A fused boss counts only at home

    func testAWonAndCaughtRunLeavesNoBossOfAnySpeciesBehindButTheFusionsEgg() throws {
        let s = try store { $0.dex.removeAll { self.birds.contains($0.finalID) } }
        var (e, context) = started()
        walk(&e, context)
        let fusion = try XCTUnwrap(e.boss.fusion)
        s.changeDungeons { $0.expedition = e }
        XCTAssertEqual(s.throwAtBoss(.masterBall), true)
        XCTAssertNil(s.expedition)
        let progress = s.dungeonProgress
        XCTAssertEqual(progress.wins(lab), 1)
        for species in [fusion.head, fusion.body] {
            XCTAssertFalse(progress.beat(species), "\(species)")
            XCTAssertFalse(progress.beatInPlace(species), "\(species)")
            XCTAssertFalse(progress.caughtInDungeon(species), "\(species)")
            XCTAssertFalse(s.hasCaughtBoss(species), "\(species)")
            XCTAssertFalse(progress.wonLegendaryEgg(species, form: nil), "\(species)")
        }
        XCTAssertTrue(progress.bossesBeaten.allSatisfy { !$0.hasPrefix(lab.rawValue) })
        XCTAssertTrue((progress.bossesCaught ?? []).allSatisfy { !$0.hasPrefix(lab.rawValue) })
        XCTAssertEqual(progress.lastResult?.caught, true)
        XCTAssertEqual(s.itemCount(.legendaryFusionEgg), 2 * (e.loot.items[ItemKind.legendaryFusionEgg.rawValue] ?? 0),
                       "the chests' own, doubled by the first victory")
        XCTAssertEqual(progress.eggs.map(\.fusion), [fusion])
        XCTAssertEqual(s.state.fusionBossesCaught, 1)
    }

    func testAnAbandonedRunIsAnAbandonedRun() throws {
        let s = try store()
        XCTAssertTrue(s.startExpedition(lab, team: s.graduatedFusionIDs))
        s.abandonExpedition()
        XCTAssertNil(s.expedition)
        XCTAssertEqual(s.runs(of: lab).count, 1)
        XCTAssertEqual(s.runs(of: lab).first?.won, false)
        XCTAssertEqual(s.dungeonProgress.wins(lab), 0)
        XCTAssertTrue(s.allRuns.contains { $0.dungeon == lab })
    }
}
