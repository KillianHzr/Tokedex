import AppKit
import SwiftUI
import XCTest
@testable import Tokedex

/// The new dungeons' places, the Viridian Forest first: their identifiers, their catalog and a run of the first one.
@MainActor
final class DungeonPlaceTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private let forest = DungeonID(place: "viridianForest")

    private func graduated(_ id: Int) -> DexEntry {
        var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common, caughtAt: now)
        entry.id = "e\(id)"
        return entry
    }

    private var strong: [DexEntry] { [6, 9, 3, 25, 143, 130].map(graduated) }

    private func store(dex: [DexEntry]? = nil, catalog: DungeonCatalogKind = .new,
                       prepare: (inout CompanionState) -> Void = { _ in }) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "d"
        st.claimedTodayTokensByProvider = ["test": 0]
        st.dex = dex ?? strong
        st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
        st.dungeons.villainDay = DungeonProgress.challengePeriod(.daily, at: now)
        st.dungeons.catalog = catalog
        prepare(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("place-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { self.now }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    private func credit(_ s: CompanionStore, total: Int) {
        s.update(todayTokensByProvider: ["test": total], todayDate: "d", monthTotal: 0, burnTier: .idle,
                 limitWarning: false, hasUsageData: true)
    }

    private func win(_ s: CompanionStore, _ id: DungeonID) {
        XCTAssertTrue(s.startExpedition(id, team: Array(strong.prefix(3)).map(\.id)))
        let cost = DungeonTier.t1.cost(difficulty: 0.1)
        var total = 0
        while s.expedition != nil {
            total += cost / 5
            credit(s, total: total)
            if case .awaitingHeal? = s.expedition?.phase { s.answerEmergencyHeal(pay: false) }
        }
    }

    // MARK: Identifiers

    func testAPlaceNeverMeetsALegacyOrSharedIdentifier() {
        let others = Set((DungeonID.legacyIDs + DungeonID.sharedIDs).map(\.rawValue))
        let places = DungeonCatalog.places.map(\.id)
        XCTAssertEqual(places.count, DungeonPlace.all.count)
        for id in places {
            XCTAssertTrue(id.isPlace)
            XCTAssertTrue(id.rawValue.hasPrefix("place."))
            XCTAssertFalse(others.contains(id.rawValue))
            XCTAssertFalse(id.rawValue.contains(":"), "a boss key reads « dungeon:species »")
        }
        XCTAssertEqual(forest.rawValue, "place.viridianForest")
        XCTAssertNotEqual(forest, DungeonID.viridianForest)
        XCTAssertEqual(DungeonID.viridianForest.rawValue, "viridianForest")
        XCTAssertEqual(Set(DungeonID.allCases).count, DungeonID.allCases.count)
        XCTAssertFalse(DungeonID.viridianForest.isPlace)
    }

    func testAnUnknownIdentifierStillFailsItsElement() throws {
        let decoder = JSONDecoder()
        XCTAssertEqual(try decoder.decode(DungeonID.self, from: Data(#""place.viridianForest""#.utf8)), forest)
        XCTAssertEqual(try decoder.decode(DungeonID.self, from: Data(#""viridianForest""#.utf8)), .viridianForest)
        for raw in ["place.nowhere", "nowhere", "place.", "Place.viridianForest"] {
            XCTAssertThrowsError(try decoder.decode(DungeonID.self, from: Data("\"\(raw)\"".utf8)), raw)
            XCTAssertNil(DungeonID(rawValue: raw), raw)
        }
        var progress = DungeonProgress()
        var record = DungeonRunRecord(dungeon: forest, endedAt: now, won: true, left: false, floor: 5, floors: 5, tokens: 1,
                                      candies: 0, eggs: 0, items: 0, bossSpeciesID: 25, caught: true)
        progress.history = [record]
        record.dungeon = .viridianForest
        progress.history.append(record)
        let json = String(decoding: try JSONEncoder().encode(progress), as: UTF8.self)
            .replacingOccurrences(of: "place.viridianForest", with: "place.nowhere")
        XCTAssertEqual(try decoder.decode(DungeonProgress.self, from: Data(json.utf8)).history.map(\.dungeon), [.viridianForest])
    }

    // MARK: The Viridian Forest

    func testTheForestIsAT1KantoPlaceOpenWithSixGraduatesAndNoTeamRule() throws {
        let dungeon = DungeonCatalog.dungeon(forest)
        XCTAssertEqual(dungeon.region, .kanto)
        XCTAssertEqual(dungeon.tier, .t1)
        XCTAssertEqual(dungeon.teamSize, 3)
        XCTAssertEqual(dungeon.rules, [])
        XCTAssertEqual(dungeon.bosses, [25])
        XCTAssertEqual(dungeon.cost(difficulty: 0.1), DungeonTier.t1.cost(difficulty: 0.1))
        XCTAssertEqual(dungeon.wild, PlaceWilds.wild(placeID: "viridianForest", tier: .t1, bosses: [25]))
        XCTAssertTrue(dungeon.wild.contains(25))
        XCTAssertEqual(dungeon.name(L(.fr)), "Forêt de Jade")
        XCTAssertNotNil(DungeonSprites.trimmedImage(forest))
        XCTAssertTrue(try store().isDungeonOpen(forest))
        XCTAssertFalse(try store(dex: Array(strong.prefix(5))).isDungeonOpen(forest))
        let s = try store()
        XCTAssertEqual(s.teamRules(forest).size, 3)
        XCTAssertEqual(s.teamRules(forest).rules, [])
        XCTAssertEqual(s.dungeonCost(forest), s.dungeonCost(.viridianForest), "a T1's price")
    }

    func testThePlaceIsListedOnlyOnTheNewDungeons() throws {
        XCTAssertTrue(try store(catalog: .new).isListed(forest))
        XCTAssertFalse(try store(catalog: .legacy).isListed(forest))
        XCTAssertTrue(try store(catalog: .legacy).isListed(.viridianForest))
    }

    func testAWinOfOneCatalogTicksNothingInTheOther() throws {
        let legacyWon = try store { $0.dungeons.wins["viridianForest"] = 1; $0.dungeons.bossesBeaten = ["viridianForest:25"]
            $0.dungeons.bossesCaught = ["viridianForest:25"]; $0.dungeons.secretsCaught = ["viridianForest:251"] }
        XCTAssertEqual(legacyWon.dungeonProgress.wins(forest), 0)
        XCTAssertFalse(legacyWon.dungeonProgress.caughtInDungeon(forest, 25))
        XCTAssertFalse(legacyWon.dungeonProgress.bossesBeaten.contains(DungeonProgress.bossKey(forest, 25)))
        XCTAssertFalse(legacyWon.dungeonProgress.secretsCaught.contains(SecretBosses.key(forest, ExpeditionBoss(speciesID: 251, form: nil, isShiny: false))))

        let s = try store { $0.dungeons.wins["diglettsCave"] = 1 }
        win(s, forest)
        XCTAssertEqual(s.dungeonProgress.wins(forest), 1)
        XCTAssertEqual(s.dungeonProgress.wins(.viridianForest), 0)
        XCTAssertEqual(s.dungeonProgress.wins, ["diglettsCave": 1, "place.viridianForest": 1])
        XCTAssertTrue(s.dungeonProgress.bossesBeaten.allSatisfy { $0.hasPrefix("place.viridianForest:") })
        XCTAssertTrue(s.dungeonProgress.caughtInDungeon(forest, 25))
        XCTAssertFalse(s.dungeonProgress.caughtInDungeon(.viridianForest, 25))
        XCTAssertFalse(s.dungeonProgress.bossesBeaten.contains("viridianForest:25"))
    }

    func testAnExpeditionInTheForestRunsAndIsAbandonedLikeALegacyOne() throws {
        let s = try store()
        XCTAssertTrue(s.startExpedition(forest, team: Array(strong.prefix(3)).map(\.id)))
        XCTAssertEqual(s.expedition?.dungeon, forest)
        XCTAssertEqual(s.expedition?.floors, 5)
        XCTAssertEqual(s.expedition?.boss.speciesID, 25)
        XCTAssertNotNil(s.dungeonMenuFloor)
        s.abandonExpedition()
        XCTAssertNil(s.expedition)
        XCTAssertEqual(s.dungeonProgress.lastResult?.dungeon, forest)
        XCTAssertEqual(s.runs(of: forest).count, 1)
        XCTAssertEqual(s.runs(of: .viridianForest).count, 0)
    }

    func testAWonRunKeepsItsLootAndHistoryInTheNewCatalog() throws {
        let s = try store(dex: [6, 9, 3, 143, 130, 131].map(graduated))
        win(s, forest)
        let result = try XCTUnwrap(s.dungeonProgress.lastResult)
        XCTAssertTrue(result.won)
        XCTAssertTrue(result.firstVictory)
        XCTAssertEqual(result.dungeon, forest)
        XCTAssertTrue(s.dungeonProgress.eggs.contains { $0.sourceSpeciesID == 25 })
        XCTAssertEqual(s.runs(of: forest).first?.won, true)
    }

    // MARK: Rendering

    private func width<V: View>(_ view: V, in width: CGFloat) -> CGFloat {
        NSHostingController(rootView: view).sizeThatFits(in: CGSize(width: width, height: 10_000)).width
    }

    func testTheForestCardFitsThePopoverInEveryLanguage() throws {
        let available = PopoverMetrics.scrollContentWidth
        for language in AppLanguage.allCases {
            let s = try store()
            s.setLanguage(language)
            XCTAssertLessThanOrEqual(width(DungeonCard(store: s, id: forest) {}, in: available), available + 0.5, "\(language)")
            XCTAssertLessThanOrEqual(width(DungeonsView(store: s, nav: PopoverNavigation()), in: available), available + 0.5)
        }
    }
}
