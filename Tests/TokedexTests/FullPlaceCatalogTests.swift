import AppKit
import SwiftUI
import XCTest
@testable import Tokedex

/// The 116 places of the new dungeons, generated from `scripts/dungeon-places/places.tsv`: their counts, bosses, keys,
/// forms, scenes and the list that shows them.
@MainActor
final class FullPlaceCatalogTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func place(_ id: String) -> Dungeon { DungeonCatalog.dungeon(DungeonID(place: id)) }

    private func entry(_ id: Int) -> DexEntry {
        var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common, caughtAt: now)
        entry.id = "e\(id)"
        return entry
    }

    private func store(keys: Int = 0, prepare: (inout CompanionState) -> Void = { _ in }) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "d"
        st.claimedTodayTokensByProvider = ["test": 0]
        st.dex = [6, 9, 3, 25, 143, 130].map(entry)
        st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
        st.dungeons.villainDay = DungeonProgress.challengePeriod(.daily, at: now)
        st.dungeons.catalog = .new
        if keys > 0 { st.inventory[ItemKind.legendaryKey.rawValue] = keys }
        prepare(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("places-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { self.now }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    private func ladderWon(before id: String) -> (inout CompanionState) -> Void {
        let target = DungeonPlace.all.first { $0.id == id }!
        return { st in
            for p in DungeonPlace.all where p.region == target.region && p.tier < target.tier { st.dungeons.wins["place.\(p.id)"] = 1 }
        }
    }

    private var team: [String] { [6, 9, 3, 25, 143, 130].map { "e\($0)" } }

    // MARK: The table's counts

    func testTheCountsByRegionAndTierAreTheTablesOnes() {
        let places = DungeonPlace.all
        XCTAssertEqual(places.count, 116)
        XCTAssertEqual(Set(places.map(\.id)).count, 116)
        let table: [DungeonRegion: [Int]] = [
            .kanto: [3, 2, 5, 3, 1], .johto: [5, 1, 4, 2, 2], .hoenn: [3, 1, 3, 4, 2], .sinnoh: [2, 2, 2, 5, 4],
            .unova: [2, 2, 1, 4, 2], .kalos: [0, 3, 1, 2, 1], .alola: [0, 0, 2, 6, 2], .galar: [1, 0, 0, 5, 2],
            .hisui: [2, 0, 2, 1, 0], .paldea: [0, 0, 2, 10, 1],
        ]
        let regions: [DungeonRegion: Int] = [.kanto: 14, .johto: 14, .hoenn: 16, .sinnoh: 17, .unova: 12, .kalos: 7,
                                             .alola: 10, .galar: 8, .hisui: 5, .paldea: 13]
        for region in DungeonRegion.allCases {
            let here = places.filter { $0.region == region }
            XCTAssertEqual(here.count, regions[region], "\(region)")
            let tiers = DungeonTier.allCases.map { tier in here.filter { $0.tier == tier && !$0.isHidden }.count }
            XCTAssertEqual(tiers, table[region], "\(region)")
        }
        let tiers = DungeonTier.allCases.map { tier in places.filter { $0.tier == tier && !$0.isHidden }.count }
        XCTAssertEqual(tiers, [18, 11, 22, 42, 17])
        XCTAssertEqual(Set(places.filter(\.isHidden).map(\.id)),
                       ["southernIsland", "birthIsland", "farawayIsland", "newmoonIsland", "flowerParadise", "libertyGarden"])
        XCTAssertEqual(places.filter { !$0.midBosses.isEmpty }.map(\.id).sorted(),
                       ["crimsonMirelands", "dragonspiralTower", "ilexForest", "powerPlant", "tenCaratHill"])
        XCTAssertEqual(DungeonCatalog.places.count, 116)
    }

    func testAPlaceNeedsAKeyExactlyWhenItsTableLineSaysSo() throws {
        let s = try store()
        for place in DungeonPlace.all {
            XCTAssertEqual(place.needsKey, place.tier.keys == 1, place.id)
            XCTAssertEqual(s.keysToEnter(DungeonID(place: place.id)), place.needsKey ? 1 : 0, place.id)
        }
    }

    // MARK: Bosses

    func testEachFinalLegendaryAndMythicalIsTheBossOfOnePlaceAndDittoOfNone() {
        var places: [Int: [String]] = [:]
        for place in DungeonPlace.all {
            for boss in place.bosses + place.midBosses { places[boss, default: []].append(place.id) }
        }
        for (boss, ids) in places {
            let species = SpeciesBattleTable.all[boss]?.speciesID ?? boss
            if SpeciesInfo.lineRarity(of: species) == .legendary, SpeciesInfo.isFinal(species) {
                XCTAssertEqual(ids.count, 1, "\(boss) is the boss of \(ids)")
            }
        }
        XCTAssertNil(places[132], "Ditto")
    }

    func testEveryBossHasBattleDataAndFormsResolve() {
        for place in DungeonPlace.all {
            for key in place.bosses + place.midBosses + place.secretBosses {
                let data = SpeciesBattleTable.all[key]
                XCTAssertNotNil(data, "\(place.id) \(key)")
                if let data, data.speciesID != key {
                    XCTAssertNotNil(PokemonForm.entries(speciesID: data.speciesID).first { $0.pokemonID == key }, "\(place.id) \(key)")
                }
            }
        }
    }

    func testThePlacesBossesAreTheNotablesAndLegendariesOfTheTable() {
        XCTAssertEqual(place("viridianForest").bosses, [25])
        XCTAssertEqual(place("mtMoon").bosses, [35, 138, 140])
        XCTAssertEqual(place("powerPlant").bosses, [145], "the mid-bosses are not final bosses")
        XCTAssertEqual(DungeonPlace.all.first { $0.id == "powerPlant" }?.midBosses, [100, 101])
        XCTAssertEqual(place("hallOfOrigin").bosses, [493])
        XCTAssertEqual(place("lumioseCity").bosses.count, 10)
    }

    func testTheGalarianBirdsZacianZamazentaAndTheLakeBosses() {
        let dyna = place("dynaTreeHill")
        XCTAssertEqual(dyna.bosses, [144, 145, 146])
        XCTAssertEqual(dyna.bossForms, [144: PokemonForm("galar"), 145: PokemonForm("galar"), 146: PokemonForm("galar")])
        XCTAssertEqual(place("slumberingWeald").bosses, [888, 889], "the Hero forms")
        XCTAssertTrue(place("slumberingWeald").bossForms.isEmpty)
        XCTAssertTrue(place("cobaltCoastlands").bosses.contains(490))
        XCTAssertTrue(place("cobaltCoastlands").bosses.contains(489))
        XCTAssertEqual(place("cobaltCoastlands").tier, .t3)
    }

    func testTheGalarianBirdOfAnExpeditionFightsAsGalarian() throws {
        let s = try store(keys: 1, prepare: ladderWon(before: "dynaTreeHill"))
        XCTAssertTrue(s.startExpedition(DungeonID(place: "dynaTreeHill"), team: team))
        let boss = try XCTUnwrap(s.expedition?.boss)
        XCTAssertEqual(boss.form, PokemonForm("galar"))
        XCTAssertTrue([144, 145, 146].contains(boss.speciesID))
    }

    func testTheBossIsDrawnAtRandomAmongThePlacesAndNeverChosen() throws {
        let dungeon = place("dynaTreeHill")
        var seen = Set<Int>()
        for seed in 0..<60 {
            let started = ExpeditionEngine.start(dungeon: dungeon, team: [], rules: [], teamSize: 6, seed: UInt64(seed), cost: 1,
                                                 berries: [:], revives: [:],
                                                 context: ExpeditionContext(tier: .t4, shinyDenominator: 4096, now: now))
            XCTAssertTrue(dungeon.bosses.contains(started.boss.speciesID))
            seen.insert(started.boss.speciesID)
        }
        XCTAssertEqual(seen, [144, 145, 146])
    }

    // MARK: Ordinary places

    func testTheRuinsOfAlphAreAnOrdinaryJohtoPlaceWithZarbiAndNoMountCoronet() {
        let alph = place("ruinsOfAlph")
        XCTAssertEqual(alph.region, .johto)
        XCTAssertEqual(alph.bosses, [201])
        XCTAssertEqual(alph.tier, .t1)
        XCTAssertFalse(alph.unlocks.contains(.treasureMap))
        XCTAssertFalse(alph.unlocks.contains(.legendaryLeft))
        XCTAssertFalse(alph.id.isOffTheTiers)
        XCTAssertFalse(DungeonPlace.all.contains { $0.id == "mtCoronet" })
    }

    func testNoPlaceHasATeamRuleAndTheTeamGrowsWithTheTier() {
        for place in DungeonPlace.all {
            let dungeon = DungeonCatalog.dungeon(DungeonID(place: place.id))
            XCTAssertEqual(dungeon.rules, [], place.id)
            XCTAssertEqual(dungeon.teamSize, [3, 4, 5, 6, 6][place.tier.rawValue - 1], place.id)
        }
        XCTAssertEqual(place("hallOfOrigin").rules, [])
    }

    func testTheHideoutsKeepTheirIdentifiersAndJoinTheRegionOfTheirTeam() {
        XCTAssertEqual(VillainTeam.rocket.region, .kanto)
        XCTAssertEqual(VillainTeam.magma.region, .hoenn)
        XCTAssertEqual(VillainTeam.aqua.region, .hoenn)
        XCTAssertEqual(VillainTeam.galactic.region, .sinnoh)
        XCTAssertEqual(VillainTeam.skull.region, .alola)
        XCTAssertEqual(DungeonID.rocketHideout.rawValue, "rocketHideout")
    }

    // MARK: Keys, eggs, data kept for the next tickets

    func testALegendaryPlaceSpendsItsKeyAtTheDepartureAndKeepsItLostWhenAbandoned() throws {
        let id = DungeonID(place: "hallOfOrigin")
        let none = try store()
        XCTAssertFalse(none.canEnter(id))
        let s = try store(keys: 2) {
            ladderWon(before: "hallOfOrigin")(&$0)
            $0.dungeons.bossesBeaten = ([483, 484, 487] as [Int]).reduce(into: Set<String>()) { $0.insert("place.viridianForest:\($1)") }
        }
        XCTAssertEqual(s.keysToEnter(id), 1)
        XCTAssertTrue(s.startExpedition(id, team: team))
        XCTAssertEqual(s.itemCount(.legendaryKey), 1)
        s.abandonExpedition()
        XCTAssertEqual(s.itemCount(.legendaryKey), 1)
    }

    func testALegendaryWhoseEggWasWonInTheLegacyDungeonsGivesOnlyItsLootHere() throws {
        let s = try store(keys: 1) { ladderWon(before: "powerPlant")(&$0); $0.dungeons.legendaryEggsWon = [145] }
        let id = DungeonID(place: "powerPlant")
        XCTAssertEqual(s.bossReward(145), .lootOnly)
        XCTAssertTrue(s.startExpedition(id, team: team))
        XCTAssertEqual(s.expedition?.boss.speciesID, 145)
        XCTAssertEqual(s.expedition?.bossReward, .lootOnly)
    }

    func testTheDataTheNextTicketsUseIsKept() {
        let all = Dictionary(uniqueKeysWithValues: DungeonPlace.all.map { ($0.id, $0) })
        XCTAssertEqual(all["hallOfOrigin"]?.conditions, [493: [483, 484, 487]])
        XCTAssertEqual(all["snowpointTemple"]?.conditions, [486: [377, 378, 379]])
        XCTAssertEqual(all["mtSilver"]?.secretBosses, [146])
        XCTAssertEqual(all["coronetHighlands"]?.secretBosses, [10245, 10246])
        XCTAssertEqual(all["viridianForest"]?.isHidden, false)
        XCTAssertEqual(all["farawayIsland"]?.isHidden, true)
    }

    func testTheCardsTypesComeFromTheBossesAndTheWildPokemon() {
        let forest = place("viridianForest").themeTypes
        XCTAssertEqual(forest.first, .electric)
        XCTAssertTrue(forest.contains(.bug))
        let moon = place("mtMoon")
        XCTAssertTrue(moon.themeTypes.contains(.fairy))
        for dungeon in DungeonCatalog.places {
            XCTAssertFalse(dungeon.themeTypes.isEmpty, dungeon.id.rawValue)
            XCTAssertLessThanOrEqual(dungeon.themeTypes.count, 3)
            let bossTypes = Set(dungeon.bosses.flatMap { PokemonTypeData.types(forSpeciesID: $0) })
            XCTAssertFalse(bossTypes.isDisjoint(with: dungeon.themeTypes), dungeon.id.rawValue)
        }
    }

    // MARK: Scenes

    func testTheElevenLegacyScenesServeTheirPlacesAndTheOthersTakeTheProvisionalOne() throws {
        let legacy = ["viridianForest", "diglettsCave", "mtMoon", "pokemonTower", "dragonsDen", "powerPlant", "seafoamIslands",
                      "ceruleanCave", "victoryRoadKanto", "ruinsOfAlph", "hallOfOrigin"]
        XCTAssertEqual(Set(PlaceScenes.own.keys), Set(legacy).union(PlaceScenes.kantoJohto.keys).union(PlaceScenes.hoennSinnoh.keys)
            .union(PlaceScenes.unovaKalosAlola.keys).union(PlaceScenes.galarHisuiPaldea.keys))
        for place in DungeonPlace.all {
            XCTAssertNotNil(DungeonSprites.trimmedImage(DungeonID(place: place.id)), place.id)
        }
    }

    // MARK: The list

    func testTheListShowsEveryPlaceUnderItsRegionByTierAndTheHideoutsUnderTheirs() throws {
        let s = try store { $0.inventory[ItemKind.treasureMap.rawValue] = 1 }
        let ids = DungeonRegion.allCases.flatMap { DungeonCatalog.listed(in: $0, store: s) }
        XCTAssertEqual(ids.filter { $0.isPlace }.count, 116)
        let kanto = DungeonCatalog.listed(in: .kanto, store: s).compactMap { id in id.isPlace ? DungeonCatalog.dungeon(id).tier : nil }
        XCTAssertEqual(kanto, kanto.sorted())
    }

    /// A region's folded header counts the places it lists and those won; a hideout comes and goes, so it is not one.
    func testARegionsHeaderCountsItsPlacesAndThoseWon() throws {
        let s = try store {
            $0.dungeons.wins["place.viridianForest"] = 2
            $0.dungeons.wins["place.mtMoon"] = 1
            $0.dungeons.stashes = [VillainStash(team: .rocket, items: ["rareCandy": 3])]
        }
        let kanto = DungeonCatalog.listed(in: .kanto, store: s)
        XCTAssertTrue(kanto.contains { $0.villain == .rocket })
        let progress = DungeonCatalog.progress(in: .kanto, store: s)
        XCTAssertEqual(progress.won, 2)
        XCTAssertEqual(progress.listed, kanto.filter { $0.villain == nil }.count)
        XCTAssertEqual(DungeonCatalog.progress(in: .johto, store: s).won, 0)
    }

    func testTheTabStaysFluentWithItsEntries() throws {
        let s = try store { $0.dungeons.stashes = [] }
        let view = DungeonsView(store: s, nav: PopoverNavigation())
        let started = Date()
        let size = NSHostingController(rootView: view).sizeThatFits(in: CGSize(width: PopoverMetrics.scrollContentWidth, height: 520))
        let elapsed = Date().timeIntervalSince(started)
        XCTAssertEqual(size.width, PopoverMetrics.scrollContentWidth, accuracy: 0.5)
        XCTAssertLessThan(elapsed, 1)
    }
}
