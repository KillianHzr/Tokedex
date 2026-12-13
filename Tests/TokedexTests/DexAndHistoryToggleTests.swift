import XCTest
@testable import Tokedex

/// The Pokédex sources and the history follow the catalog the player is on (Q18): nothing of the Legacy Dungeons
/// shows once they are on the new ones, and the saved lines stay.
@MainActor
final class DexAndHistoryToggleTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_790_000_000)
    private let hall = DungeonID(place: "hallOfOrigin")
    private let jade = DungeonID(place: "viridianForest")

    private func store(_ catalog: DungeonCatalogKind) -> CompanionStore {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("dex-history-\(UUID().uuidString).json")
        try? Data(#"{"installBaselineSet":true,"dungeons":{"catalog":"\#(catalog.rawValue)"}}"#.utf8).write(to: file)
        addTeardownBlock { try? FileManager.default.removeItem(at: file) }
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { self.now }, fileURL: file, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    private func run(_ id: DungeonID, at offset: TimeInterval) -> DungeonRunRecord {
        DungeonRunRecord(dungeon: id, endedAt: now.addingTimeInterval(offset), won: true, left: false, floor: 12, floors: 12,
                         tokens: 1, candies: 0, eggs: 0, items: 0, bossSpeciesID: 25, caught: false)
    }

    func testArceusIsFoundInTheHallOfTheCatalogThePlayerIsOn() {
        XCTAssertEqual(CompanionStore.source(of: 493, in: .legacy), .dungeon(.hallOfOrigin))
        XCTAssertEqual(CompanionStore.source(of: 493, in: .new), .dungeon(hall))
    }

    func testTheNewCatalogNeverCitesALegacyDungeon() {
        for species in [493, 150, 144] {
            if case .dungeon(let id) = CompanionStore.source(of: species, in: .new) {
                XCTAssertFalse(DungeonID.legacyIDs.contains(id), "\(species)")
            }
        }
    }

    func testTheHistoryListsEveryRunOnTheLegacyDungeons() {
        let s = store(.legacy)
        s.changeDungeons { $0.history = [run(.viridianForest, at: 0), run(.daily, at: 10), run(jade, at: 20)] }
        XCTAssertEqual(s.allRuns.count, 3)
    }

    func testTheHistoryHidesTheLegacyRunsOnTheNewCatalogAndKeepsThemSaved() {
        let s = store(.new)
        s.changeDungeons { $0.history = [run(.viridianForest, at: 0), run(.daily, at: 10), run(jade, at: 20), run(.cinnabarLab, at: 30)] }
        XCTAssertEqual(s.allRuns.map(\.dungeon), [.cinnabarLab, jade, .daily])
        XCTAssertEqual(s.state.dungeons.history.count, 4)
    }

    func testTheLuckScreenCountsEveryRunItsScoreHolds() {
        let s = store(.new)
        s.changeDungeons { $0.history = [run(.viridianForest, at: 0), run(jade, at: 20)] }
        XCTAssertEqual(s.luckInputs.expeditions, 2)
    }

    func testAnOpeningIsAnnouncedOnlyInTheCatalogThePlayerIsOn() {
        XCTAssertFalse(store(.new).showsInCatalog(.viridianForest))
        XCTAssertTrue(store(.new).showsInCatalog(jade))
        XCTAssertTrue(store(.new).showsInCatalog(.daily))
        XCTAssertTrue(store(.legacy).showsInCatalog(.viridianForest))
        XCTAssertFalse(store(.legacy).showsInCatalog(jade))
    }

    func testLeavingTheLegacyDungeonsClosesAReturnFromOne() {
        let s = store(.legacy)
        let result = ExpeditionResult(dungeon: .viridianForest, won: true, startedAt: now, endedAt: now, tokens: 1, battles: 1,
                                      boss: ExpeditionBoss(speciesID: 25, form: nil, isShiny: false), caught: false,
                                      loot: ExpeditionLoot(), firstVictory: false, unlocked: [], log: [])
        s.changeDungeons { $0.lastResult = result }
        s.leaveLegacyDungeons()
        XCTAssertNil(s.state.dungeons.lastResult)
    }
}
