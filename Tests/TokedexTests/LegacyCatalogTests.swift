import XCTest
@testable import Tokedex

@MainActor
final class LegacyCatalogTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_790_000_000)

    private var strong: [DexEntry] {
        [6, 9, 3, 25, 143, 130].map { id in
            var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common, caughtAt: now)
            entry.id = "e\(id)"
            return entry
        }
    }

    private func store(prepare: (inout CompanionState) -> Void = { _ in }) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "d"
        st.claimedTodayTokensByProvider = ["test": 0]
        st.dex = strong
        st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
        prepare(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("legacy-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        let provider = StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []), rarity: .common, names: [:]))
        let s = CompanionStore(provider: provider, clock: { self.now }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
        s.oakComposeSearch = { $0.teams.first ?? [] }
        return s
    }

    func testTheMedalStepsFollowTheLegacyOrder() {
        XCTAssertEqual(DungeonMedals.dungeons(.t1), [.viridianForest, .diglettsCave])
        XCTAssertEqual(DungeonMedals.dungeons(.t2), [.mtMoon, .mtEmber])
        XCTAssertEqual(DungeonMedals.dungeons(.t3), [.victoryRoad, .pokemonTower, .dragonsDen, .powerPlant])
        XCTAssertEqual(DungeonMedals.dungeons(.t4), [.seafoamIslands, .ceruleanCave, .mtCoronet])
        XCTAssertEqual(DungeonMedals.dungeons(.t5), [.hallOfOrigin])
        XCTAssertEqual(DungeonCatalog.legacy.count, 13)
        XCTAssertEqual(DungeonCatalog.legacy.map(\.id) + DungeonCatalog.shared.map(\.id) + DungeonCatalog.places.map(\.id)
                       + DungeonCatalog.fusionLabs.map(\.id),
                       DungeonID.allCases)
        XCTAssertEqual(DungeonCatalog.all.map(\.id), DungeonID.allCases)
    }

    func testASaveKeepsItsMedalClaimsOnTheSameSteps() throws {
        let json = #"{"installBaselineSet":true,"claimedAchievements":["discoveryMedal@2","adventureMedal@1","expertMedal@5","legendsMedal@3"],"dungeons":{"wins":{"diglettsCave":1,"mtMoon":1}}}"#
        let state = try JSONDecoder().decode(CompanionState.self, from: Data(json.utf8))
        let s = try store {
            $0.claimedAchievements = state.claimedAchievements
            $0.dungeons.wins = state.dungeons.wins
            $0.dungeons.catalog = .legacy
        }
        func claimed(_ medal: ItemKind) -> [Int] { s.regionTiers(medal).filter(\.isClaimed).map(\.generation) }
        XCTAssertEqual(claimed(.discoveryMedal), [2])
        XCTAssertEqual(claimed(.adventureMedal), [1])
        XCTAssertEqual(claimed(.expertMedal), [5])
        XCTAssertEqual(claimed(.legendsMedal), [3])
        XCTAssertEqual(DungeonMedals.goals(.t1)[1].goal.species, DungeonCatalog.dungeon(.diglettsCave).bosses)
        XCTAssertEqual(state.dungeons.wins, ["diglettsCave": 1, "mtMoon": 1])
    }

    func testThePlacesOfTheNewCatalogMoveNothingOfTheLegacyOnes() throws {
        func snapshot(_ s: CompanionStore) -> String {
            let open = (DungeonCatalog.legacy + DungeonCatalog.shared.filter { !$0.id.isChallenge }).map { "\($0.id.rawValue):\(s.isDungeonOpen($0.id))" }
            let steps = DungeonTier.allCases.map { tier in
                "\(DungeonMedals.dungeons(tier).map(\.rawValue)) \(DungeonMedals.goals(tier).map { $0.goal.species })"
            }
            let door = DungeonCatalog.bossDungeons(before: .mtCoronet).map(\.rawValue)
            let advice = s.oakDungeon.map { "\($0.id.rawValue) \($0.reason)" } ?? "none"
            return (open + steps + door + [advice, "\(s.bossesLeft(DungeonCatalog.bossDungeons(before: .mtCoronet)))"])
                .joined(separator: "\n")
        }
        let legacyWins: (inout CompanionState) -> Void = { $0.dungeons.wins["diglettsCave"] = 1 }
        let before = snapshot(try store(prepare: legacyWins))
        let placeWins: (inout CompanionState) -> Void = { state in
            legacyWins(&state)
            for place in DungeonCatalog.places {
                state.dungeons.wins[place.id.rawValue] = 1
                for boss in place.bosses {
                    state.dungeons.bossesBeaten.insert(DungeonProgress.bossKey(place.id, boss))
                    state.dungeons.bossesCaught = (state.dungeons.bossesCaught ?? []).union([DungeonProgress.bossKey(place.id, boss)])
                }
            }
        }
        XCTAssertFalse(DungeonCatalog.places.isEmpty)
        XCTAssertFalse(DungeonCatalog.places.allSatisfy { place in place.bosses.allSatisfy { DungeonCatalog.bosses(of: DungeonID.legacyIDs).contains($0) } })
        XCTAssertEqual(snapshot(try store(prepare: placeWins)), before)
        XCTAssertFalse(try store(prepare: placeWins).isDungeonOpen(.mtMoon), "a place won is no Legacy Dungeon of the tier won")
    }
}
