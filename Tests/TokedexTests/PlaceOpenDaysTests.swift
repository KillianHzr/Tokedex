import XCTest
@testable import Tokedex

private struct EmptyProvider: PokeProviding {
    func line(baseSpeciesID: Int) async throws -> EvoLine {
        EvoLine(baseID: baseSpeciesID, tree: EvoNode(speciesID: baseSpeciesID, children: []), rarity: .common, names: [:])
    }
    func baseSpecies(id: Int) async throws -> BaseSpecies? { nil }
    func baseSpeciesIndex() async throws -> [BaseSpecies] { [] }
}

private final class Clock: @unchecked Sendable {
    var date: Date
    init(_ date: Date) { self.date = date }
}

/// The places open only some days (Q80 to Q85): the day read in Paris, only the departure bound to it.
@MainActor
final class PlaceOpenDaysTests: XCTestCase {
    private let windworks = DungeonID(place: "valleyWindworks")
    private let cave = DungeonID(place: "unionCave")
    private let park = DungeonID(place: "nationalPark")

    private func paris(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        DungeonCatalog.date(of: DateComponents(year: 2027, month: 1, day: day, hour: hour, minute: minute))
    }

    private func entry(_ id: Int) -> DexEntry {
        var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common, caughtAt: Date())
        entry.id = "e\(id)"
        return entry
    }

    private var team: [String] { [6, 9, 3].map { "e\($0)" } }

    private func won(before id: String) -> (inout CompanionState) -> Void {
        let target = DungeonPlace.all.first { $0.id == id }!
        return { st in
            for p in DungeonPlace.all where p.region == target.region && p.tier < target.tier { st.dungeons.wins["place.\(p.id)"] = 1 }
        }
    }

    private func store(at clock: Clock, prepare: (inout CompanionState) -> Void = { _ in }) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "d"
        st.claimedTodayTokensByProvider = ["test": 0]
        st.dex = [6, 9, 3, 25, 143, 130].map(entry)
        st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
        st.dungeons.catalog = .new
        st.dungeons.villainDay = DungeonProgress.challengePeriod(.daily, at: clock.date)
        prepare(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("open-days-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        let s = CompanionStore(provider: EmptyProvider(), clock: { clock.date }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
        s.oakComposeSearch = { $0.teams.first ?? [] }
        return s
    }

    private func macTimeZone(_ identifier: String) {
        let previous = NSTimeZone.default
        NSTimeZone.default = TimeZone(identifier: identifier)!
        addTeardownBlock { NSTimeZone.default = previous }
    }

    func testTheThreePlacesHaveTheirDays() {
        XCTAssertEqual(DungeonCatalog.dungeon(windworks).unlocks, [.graduated(6), .openDays([6])])
        XCTAssertEqual(DungeonCatalog.dungeon(cave).unlocks.last, .openDays([6]))
        XCTAssertEqual(DungeonCatalog.dungeon(park).unlocks.last, .openDays([3, 5, 7]))
        let others = DungeonPlace.all.filter { !["valleyWindworks", "unionCave", "nationalPark"].contains($0.id) }
        for place in others {
            XCTAssertFalse(DungeonCatalog.dungeon(DungeonID(place: place.id)).unlocks.contains(where: \.isOpenDays), place.id)
        }
    }

    func testAPlaceOpensOnItsDayFromParisMidnightToParisMidnight() throws {
        for zone in ["Europe/Paris", "America/Los_Angeles", "Asia/Tokyo"] {
            macTimeZone(zone)
            let clock = Clock(paris(14, 23, 59))
            let s = try store(at: clock)
            XCTAssertFalse(s.isDungeonOpen(windworks), "Thursday 23:59 in Paris, Mac in \(zone)")
            XCTAssertFalse(s.canEnter(windworks), zone)
            XCTAssertEqual(s.unmetUnlocks(windworks), [.openDays([6])], zone)
            clock.date = paris(15)
            XCTAssertTrue(s.isDungeonOpen(windworks), "Friday 0:00 in Paris, Mac in \(zone)")
            XCTAssertTrue(s.canEnter(windworks), zone)
            clock.date = paris(15, 23, 59)
            XCTAssertTrue(s.isDungeonOpen(windworks), "Friday 23:59 in Paris, Mac in \(zone)")
            clock.date = paris(16)
            XCTAssertFalse(s.isDungeonOpen(windworks), "Saturday 0:00 in Paris, Mac in \(zone)")
            XCTAssertFalse(s.canEnter(windworks), zone)
        }
    }

    func testAWonPlaceStaysShutOnTheOtherDays() throws {
        let clock = Clock(paris(14, 12))
        let s = try store(at: clock) { $0.dungeons.wins[self.windworks.rawValue] = 1 }
        XCTAssertFalse(s.isDungeonOpen(windworks))
        XCTAssertEqual(s.unmetUnlocks(windworks), [.openDays([6])])
    }

    func testTheParkOpensOnTuesdayThursdayAndSaturdayTheCaveOnFriday() throws {
        let clock = Clock(paris(11))
        let s = try store(at: clock, prepare: won(before: "unionCave"))
        for (day, open) in [(10, (false, false)), (11, (false, false)), (12, (true, false)), (13, (false, false)),
                            (14, (true, false)), (15, (false, true)), (16, (true, false)), (17, (false, false))] {
            clock.date = paris(day, 12)
            XCTAssertEqual(s.isDungeonOpen(park), open.0, "park, January \(day)")
            XCTAssertEqual(s.isDungeonOpen(cave), open.1, "cave, January \(day)")
        }
    }

    func testAnExpeditionLeftOnTheRightDayGoesOnAfterMidnight() throws {
        let clock = Clock(paris(15, 23, 59))
        let s = try store(at: clock)
        XCTAssertTrue(s.startExpedition(windworks, team: team))
        clock.date = paris(16, 0, 1)
        XCTAssertFalse(s.isDungeonOpen(windworks))
        let run = try XCTUnwrap(s.expedition)
        XCTAssertEqual(run.dungeon, windworks)
    }

    func testTheOtherDaysThePlaceIsNotRequiredToOpenTheNextTier() throws {
        let clock = Clock(paris(14, 12))
        let sinnohT1 = DungeonPlace.all.filter { $0.region == .sinnoh && $0.tier == .t1 }
        let s = try store(at: clock) { st in
            for p in sinnohT1 where p.id != "valleyWindworks" { st.dungeons.wins["place.\(p.id)"] = 1 }
        }
        XCTAssertTrue(s.isMet(.wonRegionTier(.sinnoh, .t1)))
        let johtoT3 = DungeonPlace.all.filter { $0.region == .johto && $0.tier == .t3 }
        let johto = try store(at: clock) { st in
            won(before: "unionCave")(&st)
            for p in johtoT3 where p.id != "unionCave" && p.id != "nationalPark" { st.dungeons.wins["place.\(p.id)"] = 1 }
        }
        XCTAssertTrue(johto.isMet(.wonRegionTier(.johto, .t3)))
        let next = DungeonPlace.all.first { $0.region == .johto && $0.tier == .t4 }!
        XCTAssertTrue(johto.isDungeonOpen(DungeonID(place: next.id)))
        XCTAssertEqual(DungeonCatalog.dungeon(DungeonID(place: next.id)).unlocks, [.wonRegionTier(.johto, .t3)])
    }

    func testTheyCountForTheirRegionMedal() {
        for (region, id) in [(DungeonRegion.sinnoh, "valleyWindworks"), (.johto, "unionCave"), (.johto, "nationalPark")] {
            XCTAssertTrue(DungeonMedals.places(region).contains { $0.id == id }, id)
        }
    }

    func testChenAdvisesAPlaceOnlyItsDays() async throws {
        let clock = Clock(paris(14, 12))
        let s = try store(at: clock)
        s.oakWinOdds = { $0.dungeon.id == self.windworks ? 1 : 0 }
        func advice() async -> OakDungeon? {
            while true {
                _ = s.oakDungeon
                let pending = s.oakSearchTasks.values.map { $0.task }
                guard !pending.isEmpty else { return s.oakDungeon }
                for task in pending { await task.value }
            }
        }
        var found = await advice()
        XCTAssertNotEqual(found?.id, windworks, "Thursday")
        clock.date = paris(15, 12)
        s.oakWinOdds = { $0.dungeon.id == self.windworks ? 1 : 0 }
        found = await advice()
        XCTAssertEqual(found?.id, windworks, "Friday")
    }

    func testTheClosedCardNamesItsDaysInEveryLanguage() {
        var lines = Set<String>()
        for language in AppLanguage.allCases {
            let l = L(language)
            let one = l.dungeonUnlock(.openDays([6]))
            let three = l.dungeonUnlock(.openDays([3, 5, 7]))
            let formatter = DateFormatter()
            formatter.locale = language.displayLocale
            let names = formatter.standaloneWeekdaySymbols!
            XCTAssertTrue(one.contains(names[5]), "\(language): \(one)")
            for weekday in [3, 5, 7] { XCTAssertTrue(three.contains(names[weekday - 1]), "\(language): \(three)") }
            XCTAssertFalse(one.contains("«"), "\(language)")
            lines.insert(one)
        }
        XCTAssertEqual(lines.count, AppLanguage.allCases.count)
        XCTAssertEqual(L(.fr).dungeonUnlock(.openDays([6])), "Ouvert le vendredi")
        XCTAssertEqual(L(.fr).dungeonUnlock(.openDays([3, 5, 7])), "Ouvert le mardi, le jeudi et le samedi")
        XCTAssertEqual(L(.es).dungeonUnlock(.openDays([6])), "Abierto el viernes")
        XCTAssertEqual(L(.es).dungeonUnlock(.openDays([3, 5, 7])), "Abierto el martes, el jueves y el sábado")
        XCTAssertEqual(L(.pt).dungeonUnlock(.openDays([1])), "Aberto no domingo")
        XCTAssertEqual(L(.pt).dungeonUnlock(.openDays([3, 5, 7])), "Aberto na terça-feira, na quinta-feira e no sábado")
    }
}
