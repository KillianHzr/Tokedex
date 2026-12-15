import XCTest
@testable import Tokedex

/// A What's New day dated after today in Paris shows nowhere until its date (Q76), then shows as after an update.
@MainActor
final class ScheduledChangelogTests: XCTestCase {
    private var now = Date()

    private func at(_ iso: String) -> Date { ISO8601DateFormatter().date(from: iso)! }

    private func day(_ date: String) -> ChangelogDay {
        ChangelogDay(date: date, entries: [.new("\(date)-change", { _ in date })])
    }

    private lazy var days = [day("2027-01-01"), day("2026-12-10"), day("2026-12-01")]

    private func store(_ defaults: UserDefaults) -> UsageStore {
        UsageStore(providers: [], autoRefresh: false, defaults: defaults, clock: { self.now }, changelogDays: days)
    }

    private func defaults() throws -> UserDefaults {
        let suite = "scheduled-changelog-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        addTeardownBlock { defaults.removePersistentDomain(forName: suite) }
        return defaults
    }

    func testADayWaitsForItsDateInParis() {
        XCTAssertEqual(Changelog.published(days, at: at("2026-12-31T23:59:00+01:00")).map(\.date), ["2026-12-10", "2026-12-01"])
        XCTAssertEqual(Changelog.published(days, at: at("2027-01-01T00:00:00+01:00")).map(\.date),
                       ["2027-01-01", "2026-12-10", "2026-12-01"])
    }

    func testTheDayIsParisWhateverTheMacZone() {
        let previous = NSTimeZone.default
        NSTimeZone.default = TimeZone(identifier: "America/New_York")!
        defer { NSTimeZone.default = previous }
        XCTAssertEqual(Changelog.published(days, at: at("2026-12-31T17:59:00-05:00")).count, 2)
        XCTAssertEqual(Changelog.published(days, at: at("2026-12-31T18:00:00-05:00")).count, 3)
    }

    func testBeforeItsDateTheDayIsInNeitherThePageNorTheBannerNorTheSeenSet() throws {
        now = at("2026-12-31T23:59:00+01:00")
        let d = try defaults()
        let s = store(d)
        XCTAssertEqual(s.publishedChangelogDays.map(\.date), ["2026-12-10", "2026-12-01"])
        XCTAssertEqual(s.unseenChangelogEntries.map(\.id), ["2026-12-10-change"])
        XCTAssertTrue(s.hasUnseenChangelog)
        s.markChangelogSeen()
        XCTAssertFalse(s.hasUnseenChangelog)
        XCTAssertFalse(s.changelogSeen.contains("2027-01-01-change"), "an install or a look before the date does not read it")
        XCTAssertFalse(store(d).changelogSeen.contains("2027-01-01-change"))
    }

    func testOnItsDateTheDayShowsWithItsBannerWithoutRelaunching() throws {
        now = at("2026-12-31T23:59:00+01:00")
        let s = store(try defaults())
        s.markChangelogSeen()
        XCTAssertTrue(s.unseenChangelogEntries.isEmpty)
        now = at("2027-01-01T00:00:00+01:00")
        XCTAssertEqual(s.unseenChangelogEntries.map(\.id), ["2027-01-01-change"])
        XCTAssertTrue(s.hasUnseenChangelog)
        XCTAssertEqual(s.publishedChangelogDays.first?.date, "2027-01-01")
        s.markChangelogSeen()
        XCTAssertTrue(s.unseenChangelogEntries.isEmpty)
    }

    func testAPlayerWhoInstallsAfterTheDateSeesTheLatestDayAsNew() throws {
        now = at("2027-01-01T08:00:00+01:00")
        XCTAssertEqual(store(try defaults()).unseenChangelogEntries.map(\.id), ["2027-01-01-change"])
    }

    func testTheReleaseNotesLeaveOutADayNotYetDue() {
        let before = Release.notes(excluding: ["2026-12-01-change"], at: at("2026-12-31T23:59:00+01:00"), days: days)
        XCTAssertTrue(before.contains("2026-12-10"))
        XCTAssertFalse(before.contains("2027-01-01"))
        XCTAssertTrue(Release.notes(excluding: ["2026-12-01-change", "2026-12-10-change"], at: at("2026-12-31T23:59:00+01:00"),
                                    days: days).contains("No change you can see"))
        XCTAssertTrue(Release.notes(excluding: ["2026-12-01-change", "2026-12-10-change"], at: at("2027-01-01T00:00:00+01:00"),
                                    days: days).contains("2027-01-01"))
    }
}
