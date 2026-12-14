import AppKit
import SwiftUI
import XCTest
@testable import Tokedex

/// The player's catalog: the Legacy Dungeons or the new ones, set once, left for good by the toggle.
@MainActor
final class LegacyToggleTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private var strong: [DexEntry] {
        [6, 9, 3, 25, 143, 130].map { id in
            var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common, caughtAt: now)
            entry.id = "e\(id)"
            return entry
        }
    }

    private var url = FileManager.default.temporaryDirectory

    /// A store on a save whose dungeons are this JSON, as a build from before the catalog wrote it.
    private func store(dungeons: String = "{}") -> CompanionStore {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("toggle-\(UUID().uuidString).json")
        try? Data(#"{"installBaselineSet":true,"dungeons":\#(dungeons)}"#.utf8).write(to: file)
        addTeardownBlock { try? FileManager.default.removeItem(at: file) }
        url = file
        return reopen(file)
    }

    private func store(won ids: [DungeonID], catalog: String? = nil) -> CompanionStore {
        let wins = ids.map { "\"\($0.rawValue)\":1" }.joined(separator: ",")
        return store(dungeons: #"{"wins":{\#(wins)}\#(catalog.map { #","catalog":"\#($0)""# } ?? "")}"#)
    }

    private func reopen(_ url: URL) -> CompanionStore {
        CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                             rarity: .common, names: [:])),
                       clock: { self.now }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    private func run(_ id: DungeonID, in s: CompanionStore) {
        let members = strong.prefix(3).compactMap { entry in
            DungeonTeamBuilder.spec(for: entry).map { ExpeditionMember(entryID: entry.id, spec: $0) }
        }
        let dungeon = DungeonCatalog.dungeon(id)
        let context = ExpeditionContext(tier: dungeon.tier, shinyDenominator: 64, now: now)
        let e = ExpeditionEngine.start(dungeon: dungeon, team: members, rules: [], teamSize: 3, seed: 1, cost: 1,
                                       berries: [:], revives: [:], context: context)
        s.changeDungeons { $0.expedition = e }
    }

    // MARK: Where a player starts (Q8)

    func testAPlayerWithALegacyWinStartsOnTheLegacyDungeons() {
        let s = store(won: [.mtMoon])
        XCTAssertEqual(s.dungeonCatalog, .legacy)
        XCTAssertTrue(s.showsLegacyToggle)
    }

    func testAPlayerWithoutOneStartsOnTheNewDungeonsWithoutToggle() {
        let s = store(won: [.daily, .cinnabarLab, .rocketHideout])
        XCTAssertEqual(s.dungeonCatalog, .new, "a challenge's, the Lab's or a hideout's win is no Legacy Dungeon's")
        XCTAssertFalse(s.showsLegacyToggle)
        XCTAssertEqual(store().dungeonCatalog, .new)
        XCTAssertEqual(CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                            rarity: .common, names: [:])),
                                      clock: { self.now }, fileURL: FileManager.default.temporaryDirectory.appendingPathComponent("none-\(UUID().uuidString).json"))
                        .dungeonCatalog, .new, "no save at all")
    }

    func testTheChoiceIsSetOnceAndKeptThoughALegacyWinComesLater() {
        let s = store()
        XCTAssertEqual(s.dungeonCatalog, .new)
        s.changeDungeons { $0.wins[DungeonID.viridianForest.rawValue] = 1 }
        XCTAssertEqual(s.dungeonCatalog, .new, "a legacy expedition won after the update changes nothing")
        XCTAssertEqual(store(won: [.viridianForest], catalog: "new").dungeonCatalog, .new, "a save that carries its catalog")
        XCTAssertEqual(store(won: [], catalog: "legacy").dungeonCatalog, .legacy)
    }

    func testASaveFromBeforeIsReadByQ8AndWritesTheChoice() throws {
        let s = store(won: [.diglettsCave])
        XCTAssertEqual(s.dungeonCatalog, .legacy)
        let data = try JSONEncoder().encode(s.state)
        XCTAssertTrue(String(decoding: data, as: UTF8.self).contains(#""catalog":"legacy""#))
    }

    func testAnUnknownCatalogValueIsReadByQ8() {
        XCTAssertEqual(store(won: [.mtMoon], catalog: "v9").dungeonCatalog, .legacy)
        XCTAssertEqual(store(won: [], catalog: "v9").dungeonCatalog, .new)
    }

    // MARK: The choice travels

    func testTheChoiceSurvivesTheSaveTheExportAndTheImport() throws {
        let s = store(won: [.mtMoon], catalog: "new")
        XCTAssertEqual(s.dungeonCatalog, .new)
        let decoded = try JSONDecoder().decode(CompanionState.self, from: JSONEncoder().encode(s.state))
        XCTAssertEqual(decoded.dungeons.catalog, .new)
        let envelope = SaveEnvelope(format: SaveEnvelope.formatID, schema: SaveEnvelope.schemaVersion, appVersion: "t",
                                    exportedAt: now, sourceDevice: "d", state: s.state)
        let imported = try JSONDecoder().decode(SaveEnvelope.self, from: JSONEncoder().encode(envelope))
        let rebased = SaveTransfer.rebasedForThisDevice(imported.state, current: CompanionState(), todayTokensByProvider: [:],
                                                        todayDate: "d", hasUsageData: false)
        XCTAssertEqual(rebased.dungeons.catalog, .new)
    }

    // MARK: Leaving (Q6, Q7, Q14)

    func testLeavingIsForGood() {
        let s = store(won: [.mtMoon])
        XCTAssertTrue(s.canLeaveLegacy)
        s.leaveLegacyDungeons()
        XCTAssertEqual(s.dungeonCatalog, .new)
        XCTAssertFalse(s.showsLegacyToggle, "no toggle once left, as for a player who arrived without a win")
        XCTAssertFalse(s.canLeaveLegacy)
    }

    func testTheChoiceLeftIsSavedAndReadBack() {
        let s = store(won: [.mtMoon])
        s.leaveLegacyDungeons()
        XCTAssertEqual(reopen(url).dungeonCatalog, .new, "its Legacy wins stay, the catalog stays left")
    }

    func testALegacyExpeditionBlocksTheLeave() {
        let s = store(won: [.mtMoon])
        run(.viridianForest, in: s)
        XCTAssertFalse(s.canLeaveLegacy)
        s.leaveLegacyDungeons()
        XCTAssertEqual(s.dungeonCatalog, .legacy)
    }

    func testAChallengeOrAHideoutExpeditionBlocksNothing() {
        for id in [DungeonID.daily, .weekly, .rocketHideout, .cinnabarLab] {
            let s = store(won: [.mtMoon])
            run(id, in: s)
            XCTAssertTrue(s.canLeaveLegacy, "\(id)")
            s.leaveLegacyDungeons()
            XCTAssertEqual(s.dungeonCatalog, .new, "\(id)")
        }
    }

    func testAChallengeOpenBeforeStaysOpenAfterTheLeave() {
        let s = store(won: [.victoryRoad, .seafoamIslands])
        XCTAssertTrue(s.isDungeonOpen(.daily))
        XCTAssertTrue(s.isDungeonOpen(.weekly))
        s.leaveLegacyDungeons()
        XCTAssertTrue(s.isDungeonOpen(.daily))
        XCTAssertTrue(s.isDungeonOpen(.weekly))
    }

    // MARK: What the tab shows (Q45)

    func testTheNewDungeonsTabHasTheChallengesThenTheRegionsInOrder() {
        XCTAssertEqual(DungeonRegion.allCases.map(\.rawValue),
                       ["kanto", "johto", "hoenn", "sinnoh", "unova", "kalos", "alola", "galar", "hisui", "paldea"])
    }

    func testTheClosingDateIsAConstantOfTheRelease() {
        XCTAssertEqual(DungeonCatalog.legacyClosing, DateComponents(year: 2027, month: 2, day: 1))
    }

    func testEveryNewTextIsInEveryLanguage() {
        for language in AppLanguage.allCases {
            let l = L(language)
            let texts = [l.legacyDungeonsName, l.leaveLegacyTitle, l.leaveLegacyBody, l.leaveLegacyConfirm,
                         l.legacyClosesOn, l.finishYourExpeditionFirst] + DungeonRegion.allCases.map(l.regionName)
            for text in texts { XCTAssertFalse(text.isEmpty, "\(language)") }
            XCTAssertNotEqual(l.legacyDungeonsName, l.dungeonsTab, "\(language)")
        }
        let fr = L(.fr)
        XCTAssertEqual(fr.legacyDungeonsName, "Anciens donjons")
        XCTAssertEqual(fr.dungeonsTab, "Donjons")
        XCTAssertEqual(fr.leaveLegacyTitle, "Passer aux nouveaux donjons ?")
        XCTAssertTrue(fr.leaveLegacyBody.hasPrefix("Tu ne pourras plus revenir aux anciens donjons. Tout ce que tu y as gagné reste à toi : Pokémon, formes de combat, œufs, objets et Clés. Ils ferment de toute façon le "))
        XCTAssertTrue(fr.leaveLegacyBody.contains("1 février 2027"))
        XCTAssertEqual(fr.finishYourExpeditionFirst, "Termine d'abord ton expédition")
        XCTAssertEqual(fr.leaveLegacyConfirm, "Passer")
        XCTAssertEqual(fr.regionName(.unova), "Unys")
    }

    // MARK: Rendering

    private func width<V: View>(_ view: V, in width: CGFloat) -> CGFloat {
        NSHostingController(rootView: view).sizeThatFits(in: CGSize(width: width, height: 10_000)).width
    }

    func testTheToggleAndTheConfirmationFitThePopoverInEveryLanguage() {
        let available = PopoverMetrics.scrollContentWidth
        for language in AppLanguage.allCases {
            let s = store(won: [.mtMoon])
            s.setLanguage(language)
            let used = width(LegacyToggleCard(store: s, confirming: true), in: available)
            XCTAssertLessThanOrEqual(used, available + 0.5, "\(language): \(used) pt for \(available)")
            let tab = width(DungeonsView(store: s, nav: PopoverNavigation()), in: available)
            XCTAssertLessThanOrEqual(tab, available + 0.5, "\(language) legacy tab")
            s.leaveLegacyDungeons()
            let fresh = width(DungeonsView(store: s, nav: PopoverNavigation()), in: available)
            XCTAssertLessThanOrEqual(fresh, available + 0.5, "\(language) new tab")
        }
    }
}
