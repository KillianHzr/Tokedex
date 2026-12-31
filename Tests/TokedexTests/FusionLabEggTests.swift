import XCTest
@testable import Tokedex

private struct AnyLineProvider: PokeProviding {
    func line(baseSpeciesID: Int) async throws -> EvoLine {
        EvoLine(baseID: baseSpeciesID, tree: EvoNode(speciesID: baseSpeciesID, children: []), rarity: .legendary, names: [:])
    }
    func baseSpeciesIndex() async throws -> [BaseSpecies] { [BaseSpecies(id: 1, captureRate: 45)] }
    func baseSpecies(id: Int) async throws -> BaseSpecies? { BaseSpecies(id: id, captureRate: 45) }
}

private struct SpeciesNames: PokemonNameProviding {
    func names(for resource: PokemonNameResource) async throws -> [String: String] {
        ["fr": resource.name == "146" ? "Sulfura" : "Mewtwo"]
    }
}

/// A Fusion Dungeon's boss caught gives the egg of its exact fusion (F2, F13, F16).
@MainActor
final class FusionLabEggTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private let lab = DungeonID(fusionLab: "kanto")
    private let birds = [144, 145, 146, 150, 151]

    private func graduated(_ id: Int) -> DexEntry {
        var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common, caughtAt: now)
        entry.id = "e\(id)"
        return entry
    }

    private func store(prepare: (inout CompanionState) -> Void = { _ in }) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "d"
        st.claimedTodayTokensByProvider = ["test": 0]
        st.dex = Array(Set([6, 9, 3, 25, 143, 130] + Array(1...513))).sorted().map(graduated)
        st.graduatedFusions = FusionLabDoor.graduated(FusionLabDoor.six, at: now)
        FusionLabDoor.winTier4(.kanto, &st)
        st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
        st.dungeons.villainDay = DungeonProgress.challengePeriod(.daily, at: now)
        st.dungeons.catalog = .new
        st.inventory = [ItemKind.legendaryKey.rawValue: 3, ItemKind.masterBall.rawValue: 6]
        prepare(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("fusionlab-egg-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return CompanionStore(provider: AnyLineProvider(), clock: { self.now }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    private func team() -> [ExpeditionMember] {
        [248, 384, 150, 445, 149, 376].enumerated().compactMap { i, species in
            BattlerSpec.make(id: "m\(i)", speciesID: species, level: 100, hpFactor: 40, statFactor: 3)
                .map { ExpeditionMember(entryID: "m\(i)", spec: $0) }
        }
    }

    private func started(_ id: DungeonID, seed: UInt64 = 9, owned: Set<FusionKey> = [], shiny: Int = 64) -> (Expedition, ExpeditionContext) {
        let dungeon = DungeonCatalog.dungeon(id)
        let context = ExpeditionContext(tier: dungeon.tier, shinyDenominator: shiny, now: now, ownedFusions: owned)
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

    private func capture(in s: CompanionStore, id: DungeonID, seed: UInt64 = 9) throws -> FusionKey {
        var (e, context) = started(id, seed: seed)
        walk(&e, context)
        let fusion = try XCTUnwrap(e.boss.fusion)
        s.changeDungeons { $0.expedition = e }
        XCTAssertEqual(s.throwAtBoss(.masterBall), true)
        return fusion
    }

    func testTheBossCaughtGivesTheEggOfItsExactFusionAndNotTheLegendaryFusionEgg() throws {
        let s = try store()
        let fusion = try capture(in: s, id: lab)
        let eggs = s.dungeonProgress.eggs
        XCTAssertEqual(eggs.filter { $0.id.hasPrefix("fusion-") }.compactMap(\.fusion), [fusion], "the first victory doubles the items, not the boss's own egg")
        let inChests = beatenBoss().loot.items[ItemKind.legendaryFusionEgg.rawValue] ?? 0
        XCTAssertEqual(s.itemCount(.legendaryFusionEgg), 2 * inChests, "the chests' own, doubled by the first victory")
        XCTAssertEqual(s.dungeonProgress.lastResult?.loot.eggs, eggs)
    }

    private var kantoFusions: [FusionKey] {
        birds.flatMap { head in birds.filter { $0 != head }.map { FusionKey(head: head, body: $0) } }
    }

    private func beatenBoss() -> Expedition {
        var (e, context) = started(lab)
        walk(&e, context)
        return e
    }

    private func capture(_ fusions: [FusionKey], in s: CompanionStore) {
        let beaten = beatenBoss()
        for (index, fusion) in fusions.enumerated() {
            var run = beaten
            run.seed = UInt64(1_000 + index)
            run.boss = ExpeditionBoss(speciesID: fusion.head, form: nil, isShiny: false, fusionBody: fusion.body)
            s.changeBag(.masterBall, by: 1)
            s.changeDungeons { $0.expedition = run }
            XCTAssertEqual(s.throwAtBoss(.masterBall), true)
        }
    }

    private func bossEggs(_ s: CompanionStore) -> [FusionKey] {
        s.dungeonProgress.eggs.filter { $0.id.hasPrefix("fusion-") }.compactMap(\.fusion)
    }

    private func reward(_ fusion: FusionKey, in s: CompanionStore) -> Expedition.BossReward {
        s.bossReward(for: ExpeditionBoss(speciesID: fusion.head, form: nil, isShiny: false, fusionBody: fusion.body), in: lab)
    }

    func testEachExactFusionGivesItsEggOnce() throws {
        let s = try store()
        let fusion = FusionKey(head: 144, body: 150), mirror = FusionKey(head: 150, body: 144)
        XCTAssertEqual(reward(fusion, in: s), .ownEgg)
        capture([fusion], in: s)
        XCTAssertEqual(reward(fusion, in: s), .lootOnly)
        XCTAssertEqual(reward(mirror, in: s), .ownEgg, "the same pair the other way round is another fusion")
        capture([mirror], in: s)
        XCTAssertEqual(reward(mirror, in: s), .lootOnly)
        XCTAssertEqual(bossEggs(s), [fusion, mirror])
        let reread = try store { $0 = try! JSONDecoder().decode(CompanionState.self, from: JSONEncoder().encode(s.state)) }
        XCTAssertEqual(reward(fusion, in: reread), .lootOnly, "kept by the save")
    }

    func testABossLetGoKeepsItsEggForNextTime() throws {
        let s = try store()
        let run = beatenBoss()
        s.changeDungeons { $0.expedition = run }
        s.endCapture()
        XCTAssertEqual(s.dungeonProgress.lastResult?.won, true)
        XCTAssertEqual(reward(try XCTUnwrap(run.boss.fusion), in: s), .ownEgg)
    }

    func testThePageCountsTheFusionsCaught() throws {
        let s = try store()
        func slots() -> BossSlots {
            BossSlots(store: s, id: lab, dungeon: DungeonCatalog.dungeon(lab), size: 44, shownAtMost: 12)
        }
        func whole() -> [Int] {
            slots().slots.compactMap { if case .met(let species, true, _) = $0 { species } else { nil } }
        }
        XCTAssertEqual([slots().caught, slots().total], [0, 20])
        XCTAssertEqual(whole(), [])
        capture([FusionKey(head: 144, body: 150)], in: s)
        XCTAssertEqual([slots().caught, slots().total], [1, 20])
        XCTAssertEqual(whole(), [144, 150], "its head and its body")
        capture([FusionKey(head: 150, body: 144)], in: s)
        XCTAssertEqual(slots().caught, 2, "the other way round is another fusion")
        capture(kantoFusions, in: s)
        XCTAssertEqual([slots().caught, slots().total], [20, 20])
        XCTAssertEqual(whole(), birds)
        XCTAssertEqual(s.dungeonInfo(lab).bosses, birds, "every legendary stays in the draw")
    }

    func testALabGivesNoOrdinaryCandyNorEgg() throws {
        let ordinary: Set<String> = Set([ItemKind.rareCandy, .pokemonEgg, .uncommonEgg, .rareEgg, .legendaryEgg].map(\.rawValue))
        var found: Set<String> = []
        for seed in UInt64(1)...40 {
            var (e, context) = started(lab, seed: seed)
            walk(&e, context)
            guard case .capture = e.phase else { XCTFail("seed \(seed): the boss stands"); continue }
            for entry in e.log {
                if case .chest(let loot) = entry.kind { XCTAssertEqual(loot.candies, 0) }
            }
            XCTAssertEqual(e.loot.candies, 0, "seed \(seed)")
            XCTAssertGreaterThanOrEqual(e.loot.items[ItemKind.fusionCandy.rawValue] ?? 0, 4, "a T5's candies, a few lost to traps")
            found.formUnion(e.loot.items.filter { $0.value > 0 }.keys)
        }
        XCTAssertEqual(found.intersection(ordinary), [])
        XCTAssertTrue(found.isSuperset(of: [ItemKind.fusionCandy, .rareFusionEgg, .legendaryFusionEgg].map(\.rawValue)))
        var random = BattleRandom(seed: 1)
        let extras = (0..<400).reduce(into: Set<String>()) { kinds, _ in
            kinds.formUnion(CompanionStore.victoryExtras(tier: .t5, dungeon: lab, random: &random).items.keys)
        }
        XCTAssertEqual(extras, Set([ItemKind.legendaryFusionEgg, .masterBall, .superSplicers].map(\.rawValue)))
        XCTAssertFalse(found.contains(ItemKind.superSplicers.rawValue), "the boss's alone")
    }

    func testAChestsLegendaryFusionEggIsNoBossCaught() throws {
        let s = try store()
        var run = beatenBoss()
        run.loot.add(.legendaryFusionEgg)
        s.changeDungeons { $0.expedition = run }
        s.endCapture()
        XCTAssertGreaterThan(s.itemCount(.legendaryFusionEgg), 0)
        XCTAssertEqual(s.state.fusionBossesCaught, 0)
    }

    func testTheFusionsNotCaughtYetComeFirst() throws {
        let s = try store()
        func drawn() -> Set<FusionKey> {
            let dungeon = s.dungeonInfo(lab)
            let context = ExpeditionContext(tier: dungeon.tier, shinyDenominator: 64, now: now)
            return Set((1...60).compactMap { seed in
                ExpeditionEngine.start(dungeon: dungeon, team: [], rules: [], teamSize: 6, seed: seed, cost: 0, berries: [:],
                                       revives: [:], context: context).boss.fusion
            })
        }
        let left = [FusionKey(head: 144, body: 150), FusionKey(head: 151, body: 146)]
        XCTAssertGreaterThan(drawn().count, 15)
        capture(kantoFusions.filter { !left.contains($0) }, in: s)
        XCTAssertEqual(drawn(), Set(left))
        capture(left, in: s)
        XCTAssertGreaterThan(drawn().count, 15, "all caught: any of them")
    }

    func testAFirstVictoryAddsAnItemOfTheLabsChests() throws {
        let beaten = beatenBoss()
        for seed in UInt64(1)...16 {
            let s = try store()
            var run = beaten
            run.seed = seed
            s.changeDungeons { $0.expedition = run }
            s.endCapture()
            var added = try XCTUnwrap(s.dungeonProgress.lastResult?.loot.items)
            for (key, count) in run.loot.items { added[key, default: 0] -= 2 * count }
            for extra in [ItemKind.legendaryFusionEgg, .masterBall, .superSplicers] { added[extra.rawValue] = nil }
            let kinds = added.filter { $0.value > 0 }.compactMap { ItemKind(rawValue: $0.key) }
            XCTAssertEqual(kinds.count, 1, "seed \(seed)")
            XCTAssertTrue(kinds.allSatisfy(ExpeditionEngine.itemTable(.t5, dungeon: lab).contains), "seed \(seed): \(kinds)")
        }
    }

    func testAnEggWonLeavesTheLootOnlyWithNoThrow() throws {
        let s = try store()
        XCTAssertTrue(s.mayMeetALegendary(lab, boss: nil))
        capture(Array(kantoFusions.dropLast()), in: s)
        XCTAssertTrue(s.mayMeetALegendary(lab, boss: nil), "one fusion left to catch")
        capture(kantoFusions.suffix(1), in: s)
        XCTAssertFalse(s.mayMeetALegendary(lab, boss: nil), "no Master Ball box: nothing left to throw at")
        XCTAssertTrue(s.startExpedition(lab, team: s.graduatedFusionIDs))
        var run = try XCTUnwrap(s.expedition)
        XCTAssertEqual(run.bossReward, .lootOnly)
        run.team = team()
        walk(&run, started(lab).1)
        XCTAssertEqual(run.phase, .finished(won: true))
        XCTAssertFalse(run.log.contains { if case .capture = $0.kind { return true }; return false }, "no throw")
        XCTAssertTrue(run.loot.eggs.filter { $0.id.hasPrefix("fusion-") }.isEmpty)
    }

    func testTheCatchOddsCountNoCatchAtAFusionWhoseEggWasWon() throws {
        let s = try store()
        let won = kantoFusions[0], left = kantoFusions[1]
        capture([won], in: s)
        let runs = [won, left].map {
            DungeonTeamBuilder.Odds.WonRun(boss: ExpeditionBoss(speciesID: $0.head, form: nil, isShiny: false, fusionBody: $0.body),
                                           foundBalls: [:])
        }
        let odds = DungeonTeamBuilder.Odds(reach: 1, win: 1, runs: 2, wonRuns: runs)
        XCTAssertEqual(s.itemCount(.masterBall), 6)
        XCTAssertEqual(try XCTUnwrap(s.catchOdds(odds, in: lab, keepsMasterBall: false)), 0.5, accuracy: 1e-9)
    }

    func testABossWhoseEggWasWonComesNoLongerShinyForIt() throws {
        let known = kantoFusions.map { FusionDexEntry(key: $0.normalized, isShiny: false, firstAt: now) }
        let s = try store { $0.fusionDex = known; $0.usedSinceInstall = 0 }
        capture(kantoFusions, in: s)
        XCTAssertTrue(s.startExpedition(lab, team: s.graduatedFusionIDs))
        XCTAssertEqual(s.expedition?.boss.isShiny, false)
    }

    func testASaveFromBeforeKeepsItsRunAndItsEggs() throws {
        let run = beatenBoss()
        let egg = DungeonEgg(id: "fusion-1", baseID: 144, form: nil, isShiny: false, sourceSpeciesID: 144, isSecret: nil,
                             fusion: FusionKey(head: 144, body: 145))
        var progress = DungeonProgress()
        progress.expedition = run
        progress.eggs = [egg]
        progress.wins = [lab.rawValue: 2]
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(progress)) as? [String: Any])
        json["fusionEggsWon"] = nil
        let old = try JSONDecoder().decode(DungeonProgress.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertEqual(old.expedition, run)
        XCTAssertEqual(old.eggs, [egg])
        XCTAssertEqual(old.wins(lab), 2)
        let s = try store { $0.dungeons.expedition = old.expedition }
        XCTAssertNil(s.expedition, "the throws go by themselves at the launch")
        XCTAssertEqual(bossEggs(s), [try XCTUnwrap(run.boss.fusion)])
        XCTAssertEqual(reward(try XCTUnwrap(run.boss.fusion), in: s), .lootOnly)
    }

    func testTheEggIsNoPokedexNorLegendaryEggEntry() throws {
        let s = try store { $0.dex.removeAll { self.birds.contains($0.finalID) } }
        let fusion = try capture(in: s, id: lab)
        for species in [fusion.head, fusion.body] {
            XCTAssertFalse(s.hasCaughtBoss(species), "\(species)")
            XCTAssertFalse(s.hasWonLegendaryEgg(species), "\(species)")
            XCTAssertFalse(s.dungeonProgress.wonLegendaryEgg(species, form: nil), "\(species)")
            XCTAssertFalse(s.state.bossesCaughtBefore.contains { $0.hasSuffix(":\(species)") }, "\(species)")
        }
        XCTAssertEqual(s.state.fusionDex.count, 0)
    }

    func testTheFusionBossesCaughtCountsTheEggs() throws {
        let s = try store { $0.dungeons.wins[self.lab.rawValue] = 1 }
        _ = try capture(in: s, id: lab)
        XCTAssertEqual(s.state.fusionBossesCaught, 1)
        s.changeBag(.masterBall, by: 6)
        _ = try capture(in: s, id: lab, seed: 10)
        XCTAssertEqual(s.state.fusionBossesCaught, 2)
    }

    func testTheLegacyLabStillGivesTheLegendaryFusionEgg() throws {
        let s = try store { $0.dungeons.catalog = .legacy }
        var (e, context) = started(.cinnabarLab)
        walk(&e, context)
        XCTAssertNotNil(e.boss.fusion)
        s.changeDungeons { $0.expedition = e }
        XCTAssertEqual(s.throwAtBoss(.masterBall), true)
        XCTAssertGreaterThan(s.itemCount(.legendaryFusionEgg), 0)
        XCTAssertTrue(s.dungeonProgress.eggs.isEmpty)
        XCTAssertEqual(s.state.fusionBossesCaught, s.itemCount(.legendaryFusionEgg))
    }

    func testTheEggIsNamedByItsFusionAndDrawnAsAFusionEgg() async throws {
        let key = FusionKey(head: 146, body: 150)
        let egg = DungeonEgg(id: "f", baseID: 146, form: nil, isShiny: false, sourceSpeciesID: 146, isSecret: nil, fusion: key)
        XCTAssertEqual(egg.eggKind, .fusion(.types(head: 146, body: 150)), "the Super Splicers' egg of its two types")
        XCTAssertFalse(egg.isLegendary)
        let store = PokemonNameDisplayStore()
        for species in [146, 150] { _ = await store.load(PokemonNameResource(kind: .pokemonSpecies, name: String(species)), provider: SpeciesNames()) }
        let names = store.names
        let l = L(.fr)
        XCTAssertEqual(DungeonEggTitle.text(egg, l: l, language: .fr, names: names),
                       l.eggOf(FusionRules.name(head: "Sulfura", body: "Mewtwo")))
        XCTAssertNotEqual(DungeonEggTitle.text(egg, l: l, language: .fr, names: names),
                          DungeonEggTitle.text(DungeonEgg(id: "g", baseID: 146, form: nil, isShiny: false, sourceSpeciesID: 146,
                                                          isSecret: nil), l: l, language: .fr, names: names))
    }

    func testAnEggOfASaveFromBeforeHasNoFusion() throws {
        let old = #"{"id":"boss-1","baseID":144,"isShiny":false,"sourceSpeciesID":144}"#
        let egg = try JSONDecoder().decode(DungeonEgg.self, from: Data(old.utf8))
        XCTAssertNil(egg.fusion)
        let withFusion = DungeonEgg(id: "f", baseID: 146, form: nil, isShiny: true, sourceSpeciesID: 146, isSecret: nil,
                                    fusion: FusionKey(head: 146, body: 150))
        XCTAssertEqual(try JSONDecoder().decode(DungeonEgg.self, from: JSONEncoder().encode(withFusion)), withFusion)
    }

    func testAFusionEggHatchesExactlyItsFusionShinyWhenTheBossWas() async throws {
        let key = FusionKey(head: 146, body: 150)
        let egg = DungeonEgg(id: "f", baseID: 146, form: nil, isShiny: true, sourceSpeciesID: 146, isSecret: nil, fusion: key)
        let s = try store { $0.dungeons.eggs = [egg] }
        XCTAssertTrue(s.canUseDungeonEgg("f"))
        XCTAssertTrue(s.useDungeonEgg("f"))
        XCTAssertTrue(s.dungeonProgress.eggs.isEmpty)
        XCTAssertNil(s.state.active)
        XCTAssertTrue(s.state.eggIsFusion)
        XCTAssertEqual(s.state.pendingHatchID, 146)
        XCTAssertEqual(s.state.pendingFusionPartner, FusionPartner(speciesID: 150, form: nil, isHead: false))
        s.setEggUsageForTesting(s.eggHatchThreshold)
        await s.hatchIfNeeded()
        XCTAssertEqual(s.state.active?.fusionKey?.normalized, key.normalized)
        XCTAssertEqual(s.state.active?.isShiny, true)
        XCTAssertEqual(s.state.fusionDex.map(\.key.normalized), [key.normalized])
        XCTAssertEqual(s.state.fusionDex.first?.isShiny, true)
    }

    /// Won once: Home's choice, changed while it incubates, draws nothing in its place.
    func testHomesChoiceNeverDrawsAnotherFusionInItsPlace() async throws {
        for start in [HatchMode.pokemon, .fusion] {
            let key = FusionKey(head: 146, body: 150)
            let egg = DungeonEgg(id: "f", baseID: 146, form: nil, isShiny: true, sourceSpeciesID: 146, isSecret: nil, fusion: key)
            let s = try store { $0.dungeons.eggs = [egg]; $0.hatchMode = start }
            XCTAssertTrue(s.useDungeonEgg("f"))
            s.setHatchMode(start == .fusion ? .pokemon : .fusion)
            s.setHatchMode(start)
            s.setHatchMode(start == .fusion ? .pokemon : .fusion)
            XCTAssertTrue(s.state.eggIsFusion)
            XCTAssertEqual(s.state.pendingHatchID, 146)
            XCTAssertEqual(SaveTransfer.sanitized(s.state).eggLabFusion, key, "read back at a launch")
            s.setEggUsageForTesting(s.eggHatchThreshold)
            await s.hatchIfNeeded()
            XCTAssertEqual(s.state.active?.fusionKey?.normalized, key.normalized)
            XCTAssertEqual(s.state.active?.isShiny, true)
            XCTAssertNil(s.state.eggLabFusion)
        }
    }

    /// Arceus hatches only from the Hall of Origin's egg, but a lab's fusion of it is its own egg.
    func testAFusionOfArceusKeepsItsPreRoll() async throws {
        let key = FusionKey(head: 493, body: 150)
        let egg = DungeonEgg(id: "f", baseID: 493, form: nil, isShiny: false, sourceSpeciesID: 493, isSecret: nil, fusion: key)
        let s = try store { $0.dungeons.eggs = [egg] }
        XCTAssertTrue(s.useDungeonEgg("f"))
        s.setEggUsageForTesting(s.eggHatchThreshold)
        await s.hatchIfNeeded()
        XCTAssertEqual(s.state.active?.fusionKey?.normalized, key.normalized)
    }

    func testAPlainFusionEggHatchesItsFusionNotShiny() async throws {
        let key = FusionKey(head: 144, body: 145)
        let egg = DungeonEgg(id: "f", baseID: 144, form: nil, isShiny: false, sourceSpeciesID: 144, isSecret: nil, fusion: key)
        let s = try store { $0.dungeons.eggs = [egg]; $0.usedSinceInstall = 0 }
        XCTAssertTrue(s.useDungeonEgg("f"))
        XCTAssertFalse(s.state.pendingShiny)
        s.setEggUsageForTesting(s.eggHatchThreshold)
        await s.hatchIfNeeded()
        XCTAssertEqual(s.state.active?.fusionKey?.normalized, key.normalized)
    }

    func testTheBossComesShinyWhenItsFusionIsInTheFusionPokedex() throws {
        let (plain, _) = started(lab, shiny: 1_000_000_000)
        let fusion = try XCTUnwrap(plain.boss.fusion)
        XCTAssertFalse(plain.boss.isShiny)
        let (known, _) = started(lab, owned: [fusion], shiny: 1_000_000_000)
        XCTAssertEqual(known.boss.fusion, fusion)
        XCTAssertTrue(known.boss.isShiny)
        let mirror = FusionKey(head: fusion.body, body: fusion.head)
        let (other, _) = started(lab, owned: [mirror], shiny: 1_000_000_000)
        XCTAssertFalse(other.boss.isShiny, "the same pair the other way round is another fusion")
    }

    func testTheLegacyLabsBossIgnoresTheFusionPokedex() throws {
        let all = Set(birds.flatMap { head in birds.map { FusionKey(head: head, body: $0) } })
        let (e, _) = started(.cinnabarLab, owned: all, shiny: 1_000_000_000)
        XCTAssertFalse(e.boss.isShiny)
    }

    func testTheStoreReadsTheFusionPokedexAtTheDeparture() throws {
        let all = birds.flatMap { head in birds.map { FusionKey(head: head, body: $0) } }
        let s = try store { st in
            st.fusionDex = all.map { FusionDexEntry(key: $0.normalized, isShiny: false, firstAt: self.now) }
            st.usedSinceInstall = 0
        }
        XCTAssertTrue(s.startExpedition(lab, team: s.graduatedFusionIDs))
        XCTAssertEqual(s.expedition?.boss.isShiny, true)
    }

    func testABossShinyForItsEggIsNoLuckInTheJournal() throws {
        func shinyTrials(_ known: [FusionKey]) throws -> Int {
            let s = try store { st in
                st.fusionDex = known.map { FusionDexEntry(key: $0.normalized, isShiny: false, firstAt: self.now) }
                st.usedSinceInstall = 0
            }
            XCTAssertTrue(s.startExpedition(lab, team: s.graduatedFusionIDs))
            return try XCTUnwrap(s.expedition?.draws).filter { $0.kind == .bossShiny }.reduce(0) { $0 + $1.trials }
        }
        XCTAssertEqual(try shinyTrials([]), 1, "a fusion never had: rolled at the departure")
        XCTAssertEqual(try shinyTrials(kantoFusions), 0, "a fusion already had: shiny without a roll")
    }

    func testTheBossIsCaughtForItsEggEvenWhenItsLegendariesEggsWereWon() throws {
        let s = try store { st in
            st.dungeons.legendaryEggsWon = Set(self.birds)
            st.usedSinceInstall = 0
        }
        XCTAssertTrue(s.startExpedition(lab, team: s.graduatedFusionIDs))
        XCTAssertNotNil(s.expedition?.boss.fusion)
        XCTAssertNil(s.expedition?.bossReward)
    }
}
