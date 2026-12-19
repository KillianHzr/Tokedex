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
        st.graduatedFusions = [GraduatedFusion(id: GraduatedFusion.idPrefix + "a", key: FusionKey(head: 4, body: 1), isShiny: false,
                                               rarity: .rare, nature: .modest, profile: PokemonProfile.generate(seed: 3), caughtAt: now)]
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
        XCTAssertEqual(s.itemCount(.legendaryFusionEgg), 0)
        XCTAssertEqual(s.dungeonProgress.lastResult?.loot.eggs, eggs)
        XCTAssertEqual(s.dungeonProgress.lastResult?.loot.items[ItemKind.legendaryFusionEgg.rawValue] ?? 0, 0)
    }

    func testEveryCaptureGivesItsOwnFusionEgg() throws {
        let s = try store { $0.dungeons.wins[self.lab.rawValue] = 4 }
        var fusions: [FusionKey] = []
        for seed in [9, 10, 11] as [UInt64] {
            fusions.append(try capture(in: s, id: lab, seed: seed))
            s.changeBag(.masterBall, by: 6)
        }
        let bossEggs = s.dungeonProgress.eggs.filter { $0.id.hasPrefix("fusion-") }
        XCTAssertEqual(bossEggs.compactMap(\.fusion), fusions)
        XCTAssertEqual(Set(bossEggs.map(\.id)).count, 3)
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
        XCTAssertTrue(s.startExpedition(lab, team: s.state.dex.prefix(6).map(\.id)))
        XCTAssertEqual(s.expedition?.boss.isShiny, true)
    }

    func testTheBossIsCaughtForItsEggEvenWhenItsLegendariesEggsWereWon() throws {
        let s = try store { st in
            st.dungeons.legendaryEggsWon = Set(self.birds)
            st.usedSinceInstall = 0
        }
        XCTAssertTrue(s.startExpedition(lab, team: s.state.dex.prefix(6).map(\.id)))
        XCTAssertNotNil(s.expedition?.boss.fusion)
        XCTAssertNil(s.expedition?.bossReward)
    }
}
