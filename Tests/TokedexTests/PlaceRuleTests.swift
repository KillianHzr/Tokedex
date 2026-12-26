import AppKit
import SwiftUI
import XCTest
@testable import Tokedex

/// The team rule of each place of the last two tiers (Q151 to Q154), against the table the owner validated on 2026-12-23.
@MainActor
final class PlaceRuleTests: XCTestCase {
    /// NL no legendary, L1 one legendary at most, ST a shared type, OR the place's region only, PC Uncommon at most, else
    /// the banned type.
    private static let table = """
        powerPlant ground
        seafoamIslands fire
        victoryRoadKanto OR
        ceruleanCave psychic
        burnedTower PC
        ilexForest fire
        bellTower ST
        whirlIslands L1
        ancientTomb steel
        birthIsland L1
        desertRuins NL
        farawayIsland psychic
        forina PC
        islandCave fire
        southernIsland ST
        caveOfOrigin OR
        skyPillar dragon
        flowerParadise flying
        fullmoonIsland dark
        lakeAcuity ST
        lakeValor PC
        lakeVerity L1
        newmoonIsland fairy
        starkMountain ground
        hallOfOrigin ST
        snowpointTemple OR
        spearPillar NL
        turnbackCave dragon
        abundantShrine flying
        libertyGarden L1
        mistraltonCave PC
        pinwheelForest fire
        victoryRoadUnova OR
        dragonspiralTower ST
        giantChasm NL
        lumioseCity NL
        terminusCave ground
        teamFlareSecretHq PC
        aetherParadise ST
        ruinsOfAbundance fairy
        ruinsOfConflict electric
        ruinsOfHope water
        ruinsOfLife psychic
        tenCaratHill NL
        altarOfTheMoone steel
        altarOfTheSunne ghost
        crownShrine L1
        dynaTreeHill flying
        masterDojo ST
        okoyaForest fire
        splitDecisionRuins NL
        energyPlant dragon
        slumberingWeald steel
        crimsonMirelands fairy
        areaZeroUnderdepths ST
        dreadedDen poison
        firescourgeShrine water
        grasswitherShrine fire
        groundblightShrine fairy
        icerendShrine fighting
        loyaltyPlaza PC
        oniMountain OR
        paradiseBarrens psychic
        wistfulFields NL
        areaZero L1
        """

    private var expected: [(id: String, code: String)] {
        Self.table.split(separator: "\n").map { line in
            let parts = line.split(separator: " ").map(String.init)
            return (parts[0], parts[1])
        }
    }

    private func rule(_ code: String, region: DungeonRegion) throws -> DungeonRule {
        switch code {
        case "NL": return .noLegendary
        case "L1": return .atMostOneLegendary
        case "ST": return .sharedType
        case "OR": return .onlyRegion(region)
        case "PC": return .maxRarity(.uncommon)
        default: return .bannedType(try XCTUnwrap(PokemonType(rawValue: code), code))
        }
    }

    private func candidate(_ species: Int, fusion: FusionKey? = nil) -> DungeonCandidate {
        var made = DungeonCandidate(entryID: "e\(species)", speciesID: species, baseID: SpeciesInfo.baseID(of: species), form: nil,
                                    rarity: .common, isShiny: false)
        made.fusion = fusion
        return made
    }

    // MARK: The region's rule

    func testARegionsRuleRefusesAPokemonOfAnotherRegionOnItsOwn() {
        XCTAssertTrue(DungeonTeamRules.admits(candidate(6), rules: [.onlyRegion(.kanto)]))
        XCTAssertFalse(DungeonTeamRules.admits(candidate(157), rules: [.onlyRegion(.kanto)]))
        XCTAssertTrue(DungeonTeamRules.admits(candidate(818), rules: [.onlyRegion(.galar)]))
        XCTAssertFalse(DungeonTeamRules.holds(.onlyRegion(.kanto), for: [candidate(6), candidate(157)]))
    }

    func testAFusionIsOfItsHeadsRegion() {
        let kantoHead = candidate(157, fusion: FusionKey(head: 6, body: 157)), johtoHead = candidate(6, fusion: FusionKey(head: 157, body: 6))
        XCTAssertTrue(DungeonTeamRules.admits(kantoHead, rules: [.onlyRegion(.kanto)]))
        XCTAssertFalse(DungeonTeamRules.admits(johtoHead, rules: [.onlyRegion(.kanto)]))
    }

    func testTheRegionsRuleReadsInEveryLanguage() {
        XCTAssertEqual(AppLanguage.allCases.map { L($0).dungeonRule(.onlyRegion(.unova)) },
                       ["하나만", "Unova only", "イッシュのみ", "Solo Teselia", "Unys seulement", "Só Unova", "Nur Einall", "Только Юнова"])
        for region in DungeonRegion.allCases {
            for language in AppLanguage.allCases {
                let l = L(language)
                XCTAssertTrue(l.dungeonRule(.onlyRegion(region)).contains(l.regionName(region)), "\(language) \(region)")
            }
        }
    }

    // MARK: The table

    func testEachPlaceOfTheLastTwoTiersHasItsRule() throws {
        XCTAssertEqual(expected.count, 65)
        let rules = Dictionary(uniqueKeysWithValues: expected.map { ($0.id, $0.code) })
        for place in DungeonPlace.all {
            let found = DungeonCatalog.dungeon(DungeonID(place: place.id)).rules
            if place.tier < .t4 {
                XCTAssertEqual(found, [], place.id)
            } else {
                XCTAssertEqual(found, [try rule(try XCTUnwrap(rules[place.id], place.id), region: place.region)], place.id)
            }
        }
    }

    func testTwoPlacesOfOneTierInARegionNeverShareTheirRule() {
        var seen: [String: String] = [:]
        for place in DungeonPlace.all where place.tier >= .t4 {
            let key = "\(place.region) \(place.tier) \(DungeonCatalog.dungeon(DungeonID(place: place.id)).rules)"
            XCTAssertNil(seen[key], "\(place.id) has the rule of \(seen[key] ?? "")")
            seen[key] = place.id
        }
    }

    // MARK: The card

    func testAnOpenPlaceSaysItsRuleAndAClosedOneOnlyWhatOpensIt() throws {
        let s = try store([])
        s.setLanguage(.fr)
        let road = DungeonID(place: "victoryRoadKanto")
        XCTAssertEqual(DungeonCard.teamLine(road, locked: false, store: s), "6 Pokémon · Kanto seulement")
        XCTAssertEqual(DungeonCard.teamLine(road, locked: true, store: s), "6 Pokémon")
        XCTAssertEqual(DungeonCard.teamLine(.dragonsDen, locked: true, store: s), "6 Pokémon · 1 légendaire au plus")
    }

    // MARK: Too few Pokémon for the rule

    private func graduated(_ id: Int) -> DexEntry {
        var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common, caughtAt: now)
        entry.id = "e\(id)"
        return entry
    }

    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    /// Every place under the last tier won, so the whole fourth tier is open, with a Key.
    private func store(_ species: [Int]) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.dex = species.map(graduated)
        st.dungeons.catalog = .new
        st.dungeons.villainDay = DungeonProgress.challengePeriod(.daily, at: now)
        st.inventory[ItemKind.legendaryKey.rawValue] = 1
        for place in DungeonPlace.all where !place.isHidden && place.tier < .t4 { st.dungeons.wins["place.\(place.id)"] = 1 }
        st.dungeons.battleForms = Set(BattleForms.all.map(\.key))
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("place-rule-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        let s = CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                     rarity: .common, names: [:])),
                               clock: { self.now }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
        s.oakComposeSearch = { $0.teams.first ?? [] }
        return s
    }

    private func advised(_ s: CompanionStore, only target: DungeonID) async -> DungeonID? {
        s.oakWinOdds = { $0.dungeon.id == target ? 1 : 0 }
        while true {
            _ = s.oakDungeon
            let pending = s.oakSearchTasks.values.map { $0.task }
            guard !pending.isEmpty else { return s.oakDungeon?.id }
            for task in pending { await task.value }
        }
    }

    func testSixPokemonOfTheRegionAreNeededToGo() async throws {
        let road = DungeonID(place: "victoryRoadKanto")
        let five = try store([6, 9, 3, 25, 143, 157, 260])
        XCTAssertEqual(five.composeChoice(for: road).run(), [])
        XCTAssertEqual(five.composeTeam(for: road), [])
        XCTAssertFalse(five.startExpedition(road, team: [6, 9, 3, 25, 143, 157].map { "e\($0)" }))
        let noAdvice = await advised(five, only: road)
        XCTAssertNil(noAdvice)

        let six = try store([6, 9, 3, 25, 143, 130, 157, 260])
        six.setSavedTeam([157, 6, 9, 3, 25, 143].map { "e\($0)" })
        XCTAssertEqual(six.startingTeam(for: road), [6, 9, 3, 25, 143].map { "e\($0)" })
        XCTAssertEqual(Set(six.composeTeam(for: road)), Set([6, 9, 3, 25, 143, 130].map { "e\($0)" }))
        let advice = await advised(six, only: road)
        XCTAssertEqual(advice, road)
        XCTAssertTrue(six.startExpedition(road, team: [6, 9, 3, 25, 143, 130].map { "e\($0)" }))
    }
}
