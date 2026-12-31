import XCTest
@testable import Tokedex

/// The Cinnabar Lab of today is a Legacy Dungeon (F6): in the Legacy Dungeons' list only, held by Q7 and Q9 like the others.
@MainActor
final class FusionLabLegacyTests: XCTestCase {
    private let lab = DungeonID.cinnabarLab
    private var url = FileManager.default.temporaryDirectory

    private func day(_ day: Int, month: Int = 1, year: Int = 2027) -> Date {
        DungeonCatalog.parisCalendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    private var strong: [DexEntry] {
        [6, 9, 3, 25, 143, 130].map { id in
            var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common, caughtAt: day(1))
            entry.id = "e\(id)"
            return entry
        }
    }

    private func store(at date: Date, catalog: DungeonCatalogKind?, won ids: [DungeonID] = [], species: Int = 513) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.dex = (1...species).map { DexEntry(baseID: $0, finalID: $0, chainOrder: [$0], rarity: .common, caughtAt: day(1)) }
        for id in ids { st.dungeons.wins[id.rawValue] = 1 }
        st.dungeons.catalog = catalog
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("lab-legacy-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        self.url = url
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { date }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    private func run(_ id: DungeonID, in s: CompanionStore) {
        let members = strong.prefix(3).compactMap { entry in
            DungeonTeamBuilder.spec(for: entry).map { ExpeditionMember(entryID: entry.id, spec: $0) }
        }
        let dungeon = DungeonCatalog.dungeon(id)
        let context = ExpeditionContext(tier: dungeon.tier, shinyDenominator: 64, now: day(1))
        let e = ExpeditionEngine.start(dungeon: dungeon, team: members, rules: [], teamSize: 3, seed: 1, cost: 1,
                                       berries: [:], revives: [:], context: context)
        s.changeDungeons { $0.expedition = e }
        s.persist()
    }

    func testTheLabBelongsToTheLegacyCatalogOnly() {
        XCTAssertTrue(lab.isIn(.legacy))
        XCTAssertFalse(lab.isIn(.new))
        XCTAssertTrue(DungeonID.daily.isIn(.new))
        XCTAssertTrue(DungeonID.rocketHideout.isIn(.new))
    }

    func testTheLabIsListedForALegacyPlayerOnceFusionsAreOpenAndNeverOnTheNewDungeons() throws {
        XCTAssertTrue(try store(at: day(15), catalog: .legacy).isListed(lab))
        XCTAssertFalse(try store(at: day(15), catalog: .legacy, species: 512).isListed(lab))
        XCTAssertFalse(try store(at: day(15), catalog: .new).isListed(lab))
    }

    func testTheLabKeepsItsContentAndItsPlaceAmongTheSharedOnes() {
        XCTAssertFalse(DungeonCatalog.legacy.contains { $0.id == lab })
        XCTAssertTrue(DungeonCatalog.shared.contains { $0.id == lab })
        XCTAssertTrue(lab.fusesItsPokemon)
        XCTAssertTrue(lab.isOffTheTiers)
        XCTAssertEqual(DungeonCatalog.dungeon(lab).unlocks, [.fusionGraduated])
    }

    func testTheLabRunsFollowTheHistoryRuleOfTheLegacyDungeons() throws {
        let record = DungeonRunRecord(dungeon: lab, endedAt: day(1), won: true, left: false, floor: 12, floors: 12,
                                      tokens: 1, candies: 0, eggs: 0, items: 0, bossSpeciesID: 25, caught: false)
        let legacy = try store(at: day(15), catalog: .legacy)
        legacy.changeDungeons { $0.history = [record] }
        XCTAssertEqual(legacy.allRuns.count, 1)
        let new = try store(at: day(15), catalog: .new)
        new.changeDungeons { $0.history = [record] }
        XCTAssertTrue(new.allRuns.isEmpty)
        XCTAssertEqual(new.state.dungeons.history.count, 1)
    }

    func testAnExpeditionAtTheLabGreysThePassLikeAnyLegacyDungeon() throws {
        let s = try store(at: day(15), catalog: .legacy, won: [.mtMoon])
        run(lab, in: s)
        XCTAssertFalse(s.canLeaveLegacy)
        s.leaveLegacyDungeons()
        XCTAssertEqual(s.dungeonCatalog, .legacy)
    }

    func testALabExpeditionRunsOnPastTheClosingThenNoOneCanStartThere() throws {
        let s = try store(at: day(1), catalog: .legacy, won: [.mtMoon])
        run(lab, in: s)
        let later = CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                         rarity: .common, names: [:])),
                                   clock: { self.day(6, month: 2) }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
        XCTAssertEqual(later.dungeonCatalog, .legacy)
        XCTAssertNotNil(later.expedition)
        later.changeDungeons { $0.expedition = nil }
        later.settleDungeonDates()
        XCTAssertEqual(later.dungeonCatalog, .new)
        XCTAssertFalse(later.canEnter(lab))
    }

    func testALabWinOrExpeditionAtTheFirstReadKeepsThePlayerOnTheLegacyDungeons() throws {
        XCTAssertEqual(try store(at: day(15), catalog: nil, won: [lab]).dungeonCatalog, .legacy)
        XCTAssertEqual(try store(at: day(15), catalog: nil).dungeonCatalog, .new)
    }

    func testTheMedalStepsDoNotMove() {
        XCTAssertEqual(DungeonMedals.dungeons(.t4), [.seafoamIslands, .ceruleanCave, .mtCoronet])
        XCTAssertEqual(DungeonCatalog.legacy.count, 13)
    }
}
