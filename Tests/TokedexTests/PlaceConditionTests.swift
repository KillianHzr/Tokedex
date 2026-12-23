import AppKit
import SwiftUI
import XCTest
@testable import Tokedex

/// The conditions by Pokémon (Q46): a boss that comes out of its place only once others were beaten in the new dungeons.
@MainActor
final class PlaceConditionTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private let snowpoint = DungeonID(place: "snowpointTemple")
    private let shrine = DungeonID(place: "abundantShrine")
    private let ruins = DungeonID(place: "splitDecisionRuins")
    private let hall = DungeonID(place: "hallOfOrigin")
    private let plaza = DungeonID(place: "loyaltyPlaza")
    private let coast = DungeonID(place: "cobaltCoastlands")
    private let forest = DungeonID(place: "viridianForest")
    private let regis = [377, 378, 379]

    private func graduated(_ id: Int) -> DexEntry {
        var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common, caughtAt: now)
        entry.id = "e\(id)"
        return entry
    }

    private var strong: [DexEntry] { [395, 400, 419, 457, 418, 456].map(graduated) }

    private func store(beaten: [(DungeonID, Int)] = [], inventory: [ItemKind: Int] = [.legendaryKey: 500, .masterBall: 2],
                       prepare: (inout CompanionState) -> Void = { _ in }) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "d"
        st.claimedTodayTokensByProvider = ["test": 0]
        st.dex = strong
        st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
        st.inventory = Dictionary(uniqueKeysWithValues: inventory.map { ($0.key.rawValue, $0.value) })
        st.dungeons.villainDay = DungeonProgress.challengePeriod(.daily, at: now)
        st.dungeons.bossesBeaten = Set(beaten.map { DungeonProgress.bossKey($0.0, $0.1) })
        for target in [snowpoint, shrine, ruins, hall, coast].map({ id in DungeonPlace.all.first { DungeonID(place: $0.id) == id }! }) {
            for p in DungeonPlace.all where p.region == target.region && p.tier < target.tier { st.dungeons.wins["place.\(p.id)"] = 1 }
        }
        prepare(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("condition-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { self.now }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    private func team(_ id: DungeonID) -> [String] { Array(strong.prefix(DungeonCatalog.dungeon(id).teamSize)).map(\.id) }

    // MARK: The table

    func testTheConditionsAreTheOnesOfQ46() {
        func conditions(_ id: DungeonID) -> [Int: [Int]] { DungeonCatalog.dungeon(id).conditions }
        XCTAssertEqual(conditions(snowpoint), [486: regis])
        XCTAssertEqual(conditions(shrine), [645: [641, 642]])
        XCTAssertEqual(conditions(ruins), [894: regis, 895: regis])
        XCTAssertEqual(conditions(hall), [493: [483, 484, 487]])
        XCTAssertEqual(conditions(plaza), [:], "Pecharunt has none")
        XCTAssertEqual(DungeonCatalog.places.filter { !$0.conditions.isEmpty }.count, 4)
        XCTAssertTrue(DungeonCatalog.legacy.allSatisfy { $0.conditions.isEmpty })
    }

    // MARK: Closed at the start

    func testTheThreeClosedPlacesStartClosedAndNameWhatIsMissing() throws {
        let s = try store()
        for (id, missing) in [(snowpoint, regis), (ruins, regis), (hall, [483, 484, 487])] {
            XCTAssertTrue(s.isClosedByConditions(id), "\(id)")
            XCTAssertFalse(s.isDungeonOpen(id), "\(id)")
            XCTAssertFalse(s.canEnter(id), "\(id)")
            XCTAssertEqual(s.availableBosses(id), [], "\(id)")
            XCTAssertEqual(s.missingSpecies(id), missing, "\(id)")
        }
    }

    func testTheAbundantShrineStartsOpenWithoutLandorus() throws {
        let s = try store()
        XCTAssertFalse(s.isClosedByConditions(shrine))
        XCTAssertTrue(s.isDungeonOpen(shrine))
        XCTAssertEqual(s.availableBosses(shrine), [641, 642])
        XCTAssertEqual(s.dungeonInfo(shrine).bosses, [641, 642])
        XCTAssertEqual(s.missingSpecies(shrine), [])
        for seed in 0..<40 {
            XCTAssertTrue(s.startExpedition(shrine, team: team(shrine)), "\(seed)")
            XCTAssertNotEqual(s.expedition?.boss.speciesID, 645)
            s.abandonExpedition()
        }
    }

    func testAnOrdinaryPlaceIsNeverClosedByAConditionNorHasOneMissing() throws {
        let s = try store()
        XCTAssertFalse(s.isClosedByConditions(forest))
        XCTAssertEqual(s.availableBosses(forest), [25])
        XCTAssertEqual(s.missingSpecies(forest), [])
        XCTAssertFalse(s.isClosedByConditions(.mtCoronet))
    }

    // MARK: Opening as bosses fall

    func testEachRegiBeatenInANewPlaceMovesTheTempleOneStepCloser() throws {
        let one = try store(beaten: [(forest, 377)])
        XCTAssertEqual(one.missingSpecies(snowpoint), [378, 379])
        XCTAssertTrue(one.isClosedByConditions(snowpoint))
        let two = try store(beaten: [(forest, 377), (shrine, 378)])
        XCTAssertEqual(two.missingSpecies(snowpoint), [379])
        let three = try store(beaten: [(forest, 377), (shrine, 378), (coast, 379)])
        XCTAssertFalse(three.isClosedByConditions(snowpoint))
        XCTAssertTrue(three.isDungeonOpen(snowpoint))
        XCTAssertEqual(three.availableBosses(snowpoint), [486])
        XCTAssertEqual(three.missingSpecies(snowpoint), [])
        XCTAssertFalse(try store(beaten: [(forest, 377), (shrine, 378), (coast, 379)]).isClosedByConditions(ruins))
        XCTAssertEqual(try store(beaten: [(forest, 377), (shrine, 378), (coast, 379)]).availableBosses(ruins), [894, 895])
    }

    func testTheShrineGivesLandorusOnceBothOthersFell() throws {
        let s = try store(beaten: [(forest, 641), (snowpoint, 642)])
        XCTAssertEqual(s.availableBosses(shrine), [641, 642, 645])
        var landorus = false
        for _ in 0..<60 {
            XCTAssertTrue(s.startExpedition(shrine, team: team(shrine)))
            landorus = landorus || s.expedition?.boss.speciesID == 645
            s.abandonExpedition()
        }
        XCTAssertTrue(landorus, "Landorus is in the draw")
    }

    func testTheHallOpensWithTheThreeAndTheTempleDrawsRegigigas() throws {
        let s = try store(beaten: [(forest, 483), (shrine, 484), (coast, 487)] + regis.map { (forest, $0) })
        XCTAssertTrue(s.isDungeonOpen(hall))
        XCTAssertTrue(s.startExpedition(hall, team: team(hall)))
        XCTAssertEqual(s.expedition?.boss.speciesID, 493)
        s.abandonExpedition()
        XCTAssertTrue(s.startExpedition(snowpoint, team: team(snowpoint)))
        XCTAssertEqual(s.expedition?.boss.speciesID, 486)
    }

    // MARK: Only the new dungeons count (Q5)

    func testALegacyVictoryOrTheLegacyHallDoorCountsForNothing() throws {
        let legacy = DungeonID.legacyIDs[0]
        let s = try store(beaten: regis.map { (legacy, $0) } + [(.mtCoronet, 483), (.mtCoronet, 484), (.mtCoronet, 487)]) {
            $0.dungeons.wins[DungeonID.mtCoronet.rawValue] = 1
            $0.dungeons.bossesBeaten.formUnion(["hallOfOrigin:493"])
        }
        XCTAssertEqual(s.missingSpecies(snowpoint), regis)
        XCTAssertEqual(s.missingSpecies(hall), [483, 484, 487])
        XCTAssertTrue(s.dungeonProgress.beat(377), "the Legacy door still reads its own")
        XCTAssertFalse(s.dungeonProgress.beatInPlace(377))
    }

    func testABossBeatenAsASecretInANewPlaceCounts() throws {
        let s = try store(prepare: { $0.dungeons.wins["place.viridianForest"] = 1 })
        XCTAssertTrue(s.startExpedition(coast, team: team(coast)))
        let giratina = ExpeditionBoss(speciesID: 487, form: PokemonForm("origin"), isShiny: false)
        s.changeDungeons {
            $0.expedition?.secret = SecretEncounter(boss: giratina, foes: nil, after: false, lootOnly: false)
            $0.expedition?.boss = giratina
            $0.expedition?.bossReward = nil
            $0.expedition?.log.append(ExpeditionLogEntry(id: 0, floor: 12, date: self.now,
                                                         kind: .bossReached(speciesID: 487, isShiny: false,
                                                                            form: giratina.form, secret: true), isRare: true))
            $0.expedition?.phase = .capture(throwsLeft: 3)
        }
        XCTAssertEqual(s.throwAtBoss(.masterBall), true)
        XCTAssertTrue(s.dungeonProgress.beatInPlace(487))
        XCTAssertEqual(s.missingSpecies(hall), [483, 484])
        XCTAssertFalse(s.dungeonProgress.beat(487), "not the Legacy door's")
    }

    func testAWonRunOfANewPlaceRecordsItsBossForTheReading() throws {
        let s = try store()
        XCTAssertTrue(s.startExpedition(coast, team: team(coast)))
        let boss = try XCTUnwrap(s.expedition?.boss.speciesID)
        s.changeDungeons { $0.expedition?.phase = .capture(throwsLeft: 3) }
        XCTAssertEqual(s.throwAtBoss(.masterBall), true)
        XCTAssertTrue(s.dungeonProgress.beatInPlace(boss))
    }

    // MARK: What the card says

    func testTheConditionIsWordedInEveryLanguage() {
        let texts = AppLanguage.allCases.map { L($0).placeConditionIntro }
        XCTAssertEqual(Set(texts).count, AppLanguage.allCases.count)
        XCTAssertEqual(L(.fr).placeConditionIntro, "Battre d'abord :")
        XCTAssertEqual(L(.en).placeConditionIntro, "Beat first:")
        for text in texts { XCTAssertFalse(text.isEmpty) }
    }

    private func width<V: View>(_ view: V, in width: CGFloat) -> CGFloat {
        NSHostingController(rootView: view).sizeThatFits(in: CGSize(width: width, height: 10_000)).width
    }

    func testTheClosedCardsFitThePopoverInEveryLanguage() throws {
        let available = PopoverMetrics.scrollContentWidth
        for language in AppLanguage.allCases {
            let s = try store()
            s.setLanguage(language)
            for id in [snowpoint, ruins, hall] {
                XCTAssertLessThanOrEqual(width(DungeonCard(store: s, id: id) {}, in: available), available + 0.5, "\(language)")
            }
            XCTAssertLessThanOrEqual(width(DungeonsView(store: s, nav: PopoverNavigation()), in: available), available + 0.5)
        }
    }
}
