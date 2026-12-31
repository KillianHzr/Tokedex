import XCTest
@testable import Tokedex

/// The new dungeons open at midnight in Paris on 2027-01-01 (Q74, Q76) and the Legacy Dungeons close on 2027-02-01 (Q79),
/// read in Paris whatever the Mac's zone, tried with an injected clock.
@MainActor
final class ScheduledOpeningTests: XCTestCase {
    private var now = Date()

    private func at(_ iso: String) -> Date { ISO8601DateFormatter().date(from: iso)! }

    private let eve = "2026-12-31T23:59:00+01:00"
    private let opening = "2027-01-01T00:00:00+01:00"
    private let beforeClosing = "2027-01-31T23:59:00+01:00"
    private let closing = "2027-02-01T00:00:00+01:00"

    private func store(wins ids: [DungeonID] = []) -> CompanionStore {
        let wins = ids.map { "\"\($0.rawValue)\":1" }.joined(separator: ",")
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("opening-\(UUID().uuidString).json")
        try? Data(#"{"installBaselineSet":true,"dungeons":{"wins":{\#(wins)}}}"#.utf8).write(to: file)
        addTeardownBlock { try? FileManager.default.removeItem(at: file) }
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { self.now }, fileURL: file, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    private func tick(_ s: CompanionStore) {
        s.update(todayTokensByProvider: [:], todayDate: "2027-01-01", monthTotal: 0, burnTier: .idle,
                 limitWarning: false, hasUsageData: false)
    }

    private let jade = DungeonID(place: "viridianForest")

    func testTheDatesAreMidnightInParis() {
        XCTAssertEqual(DungeonCatalog.date(of: DungeonCatalog.opening), at(opening))
        XCTAssertEqual(DungeonCatalog.date(of: DungeonCatalog.legacyClosing), at(closing))
    }

    func testTheEveOfTheOpeningTheAppIsToday() {
        XCTAssertTrue(DungeonID.allCases.contains(jade))
        now = at(eve)
        for wins in [[DungeonID.viridianForest], []] {
            let s = store(wins: wins)
            tick(s)
            XCTAssertEqual(s.dungeonCatalog, .legacy)
            XCTAssertFalse(s.showsLegacyToggle)
            XCTAssertFalse(s.canLeaveLegacy)
            XCTAssertTrue(s.isListed(.viridianForest))
            XCTAssertFalse(s.isListed(jade))
            XCTAssertFalse(s.canEnter(jade))
            XCTAssertTrue(s.showsInCatalog(.viridianForest))
            XCTAssertFalse(s.showsInCatalog(jade))
            XCTAssertTrue(s.showsMedal(DungeonMedals.medal(.t1)))
            XCTAssertFalse(s.showsMedal(.kantoMedal))
            XCTAssertNil(s.state.dungeons.catalog, "Q8 is not read before the opening")
        }
    }

    func testAtMidnightInParisQ8PicksTheCatalog() {
        now = at(opening)
        let veteran = store(wins: [.viridianForest])
        XCTAssertEqual(veteran.dungeonCatalog, .legacy)
        XCTAssertTrue(veteran.showsLegacyToggle)
        XCTAssertTrue(veteran.showsMedal(DungeonMedals.medal(.t1)))
        XCTAssertFalse(veteran.showsMedal(.kantoMedal))
        XCTAssertEqual(veteran.state.dungeons.catalog, .legacy)

        let newcomer = store()
        XCTAssertEqual(newcomer.dungeonCatalog, .new)
        XCTAssertFalse(newcomer.showsLegacyToggle)
        XCTAssertTrue(newcomer.isListed(jade))
        XCTAssertFalse(newcomer.showsInCatalog(.viridianForest))
        XCTAssertTrue(newcomer.showsMedal(.kantoMedal))
        XCTAssertEqual(newcomer.state.dungeons.catalog, .new)
    }

    func testTheChoiceIsFixedAtTheFirstReadFromTheOpening() {
        now = at(eve)
        let eveWinner = store()
        tick(eveWinner)
        eveWinner.changeDungeons { $0.wins[DungeonID.viridianForest.rawValue] = 1 }
        now = at(opening)
        XCTAssertEqual(eveWinner.dungeonCatalog, .legacy, "a win before the opening counts")

        let newcomer = store()
        now = at("2027-01-01T00:05:00+01:00")
        tick(newcomer)
        newcomer.changeDungeons { $0.wins[DungeonID.viridianForest.rawValue] = 1 }
        XCTAssertEqual(newcomer.dungeonCatalog, .new, "a win after the first read changes nothing")
    }

    func testAnExpeditionInALegacyDungeonAtTheOpeningHoldsThePlayerOnThem() {
        now = at(eve)
        let s = store()
        let dungeon = DungeonCatalog.dungeon(.viridianForest)
        let e = ExpeditionEngine.start(dungeon: dungeon, team: [], rules: [], teamSize: 3, seed: 1, cost: 1, berries: [:],
                                       revives: [:], context: ExpeditionContext(tier: dungeon.tier, shinyDenominator: 64, now: now))
        s.changeDungeons { $0.expedition = e }
        now = at(opening)
        tick(s)
        XCTAssertEqual(s.dungeonCatalog, .legacy)
    }

    func testTheOpeningTakesEffectWithoutRelaunching() {
        now = at(eve)
        let veteran = store(wins: [.viridianForest]), newcomer = store()
        tick(veteran); tick(newcomer)
        XCTAssertEqual(newcomer.dungeonCatalog, .legacy)
        XCTAssertFalse(veteran.showsLegacyToggle)
        now = at(opening)
        XCTAssertEqual(newcomer.dungeonCatalog, .new, "read at once, whatever the last update")
        XCTAssertTrue(veteran.showsLegacyToggle)
        tick(newcomer)
        XCTAssertEqual(newcomer.state.dungeons.catalog, .new)
    }

    func testAMacInNewYorkOpensAtSixInTheEveningOnDecember31() {
        let previous = NSTimeZone.default
        NSTimeZone.default = TimeZone(identifier: "America/New_York")!
        defer { NSTimeZone.default = previous }
        now = at("2026-12-31T17:59:00-05:00")
        let s = store()
        XCTAssertEqual(s.dungeonCatalog, .legacy)
        now = at("2026-12-31T18:00:00-05:00")
        XCTAssertEqual(s.dungeonCatalog, .new)
        let veteran = store(wins: [.viridianForest])
        XCTAssertTrue(veteran.showsLegacyToggle)
        now = at("2027-01-31T17:59:00-05:00")
        XCTAssertFalse(veteran.legacyIsClosed)
        now = at("2027-01-31T18:00:00-05:00")
        XCTAssertTrue(veteran.legacyIsClosed)
    }

    func testAMacFarEastOpensAtSevenInTheMorningOnJanuary1() {
        let previous = NSTimeZone.default
        NSTimeZone.default = TimeZone(identifier: "Pacific/Auckland")!
        defer { NSTimeZone.default = previous }
        now = at("2027-01-01T11:59:00+13:00")
        let s = store()
        XCTAssertEqual(s.dungeonCatalog, .legacy)
        now = at("2027-01-01T12:00:00+13:00")
        XCTAssertEqual(s.dungeonCatalog, .new)
    }

    func testTheLegacyDungeonsCloseAtMidnightInParisOnFebruary1() {
        now = at(beforeClosing)
        let s = store(wins: [.viridianForest])
        tick(s)
        XCTAssertFalse(s.legacyIsClosed)
        XCTAssertEqual(s.dungeonCatalog, .legacy)
        XCTAssertTrue(s.showsLegacyToggle)
        now = at(closing)
        XCTAssertTrue(s.legacyIsClosed)
        XCTAssertFalse(s.showsLegacyToggle)
        XCTAssertFalse(s.canEnter(.viridianForest))
        tick(s)
        XCTAssertEqual(s.dungeonCatalog, .new, "moved without relaunching")
        XCTAssertEqual(s.state.dungeons.catalog, .new)
    }

    func testTheClosingTextNamesFebruary1InParisWhateverTheMacZone() {
        let previous = NSTimeZone.default
        NSTimeZone.default = TimeZone(identifier: "America/New_York")!
        defer { NSTimeZone.default = previous }
        XCTAssertTrue(L(.fr).legacyClosesOn.contains("1 février 2027"), L(.fr).legacyClosesOn)
        XCTAssertTrue(L(.en).leaveLegacyBody.contains("February 1, 2027"), L(.en).leaveLegacyBody)
    }
}
