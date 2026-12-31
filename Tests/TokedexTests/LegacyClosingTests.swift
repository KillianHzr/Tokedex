import XCTest
@testable import Tokedex

/// The Legacy Dungeons' closing date (Q9, Q15, Q17), tried with an injected clock.
@MainActor
final class LegacyClosingTests: XCTestCase {
    private func day(_ day: Int, month: Int = 1, year: Int = 2027) -> Date {
        let calendar = DungeonCatalog.parisCalendar
        return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    private var url = FileManager.default.temporaryDirectory
    private var strong: [DexEntry] {
        [6, 9, 3, 25, 143, 130].map { id in
            var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common, caughtAt: day(1))
            entry.id = "e\(id)"
            return entry
        }
    }

    private func store(at date: Date, won ids: [DungeonID] = [.viridianForest]) -> CompanionStore {
        let wins = ids.map { "\"\($0.rawValue)\":1" }.joined(separator: ",")
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("closing-\(UUID().uuidString).json")
        try? Data(#"{"installBaselineSet":true,"dungeons":{"wins":{\#(wins)},"catalog":"legacy"}}"#.utf8).write(to: file)
        addTeardownBlock { try? FileManager.default.removeItem(at: file) }
        url = file
        return reopen(at: date)
    }

    private func reopen(at date: Date) -> CompanionStore {
        CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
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

    private func tick(_ s: CompanionStore) {
        s.update(todayTokensByProvider: [:], todayDate: "2027-02-02", monthTotal: 0, burnTier: .idle,
                 limitWarning: false, hasUsageData: false)
    }

    func testBeforeTheDateTheLegacyDungeonsStayOpenWithTheirToggle() {
        let s = store(at: day(31))
        XCTAssertEqual(s.dungeonCatalog, .legacy)
        XCTAssertTrue(s.showsLegacyToggle)
        XCTAssertTrue(s.canLeaveLegacy)
        XCTAssertEqual(s.itemCount(.greatBall), 0)
    }

    func testOnTheDateAPlayerIsOnTheNewDungeonsWithItsMedalsPaidOnce() {
        let s = store(at: day(1, month: 2))
        XCTAssertEqual(s.dungeonCatalog, .new)
        XCTAssertFalse(s.showsLegacyToggle)
        XCTAssertEqual(s.itemCount(.greatBall), 1, "the Viridian Forest's step")
        let paid = s.state.claimedAchievements
        XCTAssertTrue(paid.contains("discoveryMedal@1"))
        s.payOutLegacyMedals()
        XCTAssertEqual(s.state.claimedAchievements, paid, "paid once")
    }

    func testTheClosingPaysTheSameAsTheManualLeave() {
        let closed = store(at: day(2, month: 2), won: [.viridianForest, .diglettsCave, .mtMoon])
        let manual = store(at: day(1), won: [.viridianForest, .diglettsCave, .mtMoon])
        manual.leaveLegacyDungeons()
        XCTAssertEqual(closed.state.claimedAchievements, manual.state.claimedAchievements)
        XCTAssertEqual(closed.itemCount(.ultraBall), manual.itemCount(.ultraBall))
        XCTAssertEqual(closed.itemCount(.pokemonEgg), manual.itemCount(.pokemonEgg))
        XCTAssertGreaterThan(manual.itemCount(.ultraBall), 0)
    }

    func testTheClosingSurvivesARestart() {
        let before = store(at: day(31))
        XCTAssertEqual(before.dungeonCatalog, .legacy)
        let after = reopen(at: day(6, month: 2))
        XCTAssertEqual(after.dungeonCatalog, .new)
        XCTAssertEqual(reopen(at: day(7, month: 2)).dungeonCatalog, .new)
    }

    func testNoLegacyDungeonCanBeEnteredAfterTheDate() {
        let s = store(at: day(6, month: 2))
        XCTAssertFalse(s.canEnter(.viridianForest))
    }

    /// Before the closing day too: a defeat's card left on screen offered to go again from the new dungeons.
    func testALegacyDungeonIsClosedToAPlayerOnTheNewOnes() {
        let s = store(at: day(1))
        XCTAssertTrue(s.isDungeonOpen(.viridianForest))
        s.leaveLegacyDungeons()
        XCTAssertFalse(s.canEnter(.viridianForest))
    }

    func testARunningLegacyExpeditionEndsNormallyThenThePlayerMoves() {
        let s = store(at: day(1))
        run(.viridianForest, in: s)
        let later = reopen(at: day(6, month: 2))
        XCTAssertEqual(later.dungeonCatalog, .legacy, "held on the Legacy Dungeons while it runs")
        XCTAssertNotNil(later.expedition)
        XCTAssertFalse(later.showsLegacyToggle)
        XCTAssertFalse(later.canEnter(.mtMoon))
        later.changeDungeons { $0.expedition = nil }
        tick(later)
        XCTAssertEqual(later.dungeonCatalog, .new)
        XCTAssertTrue(later.state.claimedAchievements.contains("discoveryMedal@1"))
    }

    func testAChallengeExpeditionDoesNotHoldTheClosing() {
        let s = store(at: day(1))
        run(.daily, in: s)
        XCTAssertEqual(reopen(at: day(6, month: 2)).dungeonCatalog, .new)
    }
}
