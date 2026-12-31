import AppKit
import SwiftUI
import XCTest
@testable import Tokedex

/// The six hidden places (Q52): shown by a Treasure Map, a map and a key spent at the departure, off the ladders and the
/// medals, the v1 sources of keys and maps fed by the new dungeons.
@MainActor
final class HiddenPlaceTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private let hiddenIDs = ["southernIsland", "birthIsland", "farawayIsland", "newmoonIsland", "flowerParadise", "libertyGarden"]
    private let faraway = DungeonID(place: "farawayIsland")

    private func entry(_ id: Int) -> DexEntry {
        var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common, caughtAt: now)
        entry.id = "e\(id)"
        return entry
    }

    private var team: [String] { [6, 9, 3, 25, 143, 130].map { "e\($0)" } }

    private func store(maps: Int = 0, keys: Int = 0, seed: UInt64 = 3,
                       prepare: (inout CompanionState) -> Void = { _ in }) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "d"
        st.claimedTodayTokensByProvider = ["test": 0]
        st.dex = [6, 9, 3, 25, 143, 130].map(entry)
        st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
        st.dungeons.villainDay = DungeonProgress.challengePeriod(.daily, at: now)
        st.dungeons.catalog = .new
        st.inventory[ItemKind.treasureMap.rawValue] = maps
        st.inventory[ItemKind.legendaryKey.rawValue] = keys
        st.inventory[ItemKind.masterBall.rawValue] = 3
        prepare(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("hidden-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { self.now }, fileURL: url, rng: SeededRNG(seed: seed), difficulty: 0.1)
    }

    private func listed(_ s: CompanionStore) -> Set<DungeonID> {
        Set(DungeonRegion.allCases.flatMap { DungeonCatalog.listed(in: $0, store: s) })
    }

    func testTheSixHiddenPlacesAreTheTablesOnes() {
        XCTAssertEqual(Set(DungeonPlace.all.filter(\.isHidden).map(\.id)), Set(hiddenIDs))
        for id in hiddenIDs { XCTAssertTrue(DungeonID(place: id).isHiddenPlace) }
        XCTAssertFalse(DungeonID(place: "viridianForest").isHiddenPlace)
        XCTAssertFalse(DungeonID.ruinsOfAlph.isHiddenPlace)
    }

    func testTheyShowOnlyWithATreasureMapInTheBag() throws {
        let hidden = Set(hiddenIDs.map { DungeonID(place: $0) })
        XCTAssertTrue(listed(try store()).isDisjoint(with: hidden))
        XCTAssertTrue(listed(try store(maps: 1)).isSuperset(of: hidden))
        XCTAssertTrue(listed(try store()).contains(DungeonID(place: "viridianForest")))
    }

    func testTheyShowEvenOnceWonAsLongAsAMapIsThere() throws {
        let won: (inout CompanionState) -> Void = { $0.dungeons.wins[self.faraway.rawValue] = 1 }
        XCTAssertFalse(listed(try store(prepare: won)).contains(faraway))
        XCTAssertTrue(listed(try store(maps: 1, prepare: won)).contains(faraway))
    }

    /// In a row, a key and a map each time: as many as the Bag has of both.
    func testAChainIsCappedByTheMapsAndTheKeys() throws {
        XCTAssertEqual(try store(maps: 2, keys: 5).maxDungeonChain(faraway), 2)
        XCTAssertEqual(try store(maps: 5, keys: 3).maxDungeonChain(faraway), 3)
        XCTAssertEqual(try store().maxDungeonChain(faraway), 1)
        XCTAssertEqual(try store(maps: 1).maxDungeonChain(DungeonID(place: "viridianForest")), DungeonChain.maxCount)
    }

    /// The owner, 2026-12-23: "1×" and the item's icon on the card, the whole line on hover.
    func testACardCountsEachItemItsEntrySpends() throws {
        let s = try store(prepare: { $0.language = .fr })
        func costs(_ id: DungeonID) -> [String] {
            DungeonCard.entryCosts(id, store: s).map { "\($0.count) \($0.item.rawValue) \($0.line)" }
        }
        let key = "1 legendaryKey Entrée : 1\u{00A0}×\u{00A0}Clé\u{00A0}Légendaire"
        let map = "1 treasureMap Entrée : une\u{00A0}Carte\u{00A0}au\u{00A0}trésor"
        XCTAssertEqual(costs(DungeonID(place: "viridianForest")), [])
        XCTAssertEqual(costs(faraway), [key, map])
        XCTAssertEqual(costs(.ruinsOfAlph), [map])
        XCTAssertEqual(costs(.ceruleanCave), [key])
    }

    func testADepartureTakesAMapAndAKeyAndNeedsBoth() throws {
        XCTAssertFalse(try store(maps: 1).canEnter(faraway))
        XCTAssertFalse(try store(keys: 1).canEnter(faraway))
        let s = try store(maps: 2, keys: 2)
        XCTAssertEqual(s.keysToEnter(faraway), 1)
        XCTAssertEqual(s.mapsToEnter(faraway), 1)
        XCTAssertTrue(s.canEnter(faraway))
        XCTAssertTrue(s.startExpedition(faraway, team: team))
        XCTAssertEqual(s.itemCount(.treasureMap), 1)
        XCTAssertEqual(s.itemCount(.legendaryKey), 1)
    }

    func testThePriceStaysTheSameOnceTheEggIsWon() throws {
        let s = try store(maps: 1, keys: 1) {
            $0.dungeons.wins[self.faraway.rawValue] = 3
            $0.dungeons.legendaryEggsWon = [151]
        }
        XCTAssertEqual(s.keysToEnter(faraway), 1)
        XCTAssertEqual(s.mapsToEnter(faraway), 1)
        XCTAssertTrue(s.startExpedition(faraway, team: team))
        XCTAssertEqual(s.itemCount(.treasureMap), 0)
        XCTAssertEqual(s.itemCount(.legendaryKey), 0)
        XCTAssertFalse(try store(keys: 1) { $0.dungeons.wins[self.faraway.rawValue] = 3 }.canEnter(faraway))
    }

    func testAnOrdinaryPlaceTakesNoMap() throws {
        let id = DungeonID(place: "viridianForest")
        let s = try store(maps: 1)
        XCTAssertEqual(s.mapsToEnter(id), 0)
        XCTAssertTrue(s.startExpedition(id, team: Array(team.prefix(3))))
        XCTAssertEqual(s.itemCount(.treasureMap), 1)
    }

    func testTheRuinsOfAlphKeepTheirMap() throws {
        let s = try store(maps: 1)
        XCTAssertEqual(s.mapsToEnter(.ruinsOfAlph), 1)
        XCTAssertEqual(s.keysToEnter(.ruinsOfAlph), 0)
    }

    func testTheMapIsAnUnmetOpeningUntilOneIsInTheBag() throws {
        let s = try store(maps: 1, keys: 1)
        XCTAssertEqual(s.unmetUnlocks(faraway), [])
        XCTAssertEqual(try store(keys: 1).unmetUnlocks(faraway), [.treasureMap])
    }

    // MARK: Off the ladders and the medals

    func testAHiddenPlaceCompletesNeitherATierNorARegionMedal() throws {
        let hoennT4 = DungeonPlace.all.filter { $0.region == .hoenn && $0.tier == .t4 }
        XCTAssertTrue(hoennT4.contains { $0.isHidden })
        let s = try store {
            for p in DungeonPlace.all where p.region == .hoenn && p.tier == .t4 && p.isHidden { $0.dungeons.wins["place.\(p.id)"] = 1 }
        }
        XCTAssertFalse(s.isMet(.wonRegionTier(.hoenn, .t4)))
        let all = try store {
            for p in DungeonPlace.all where p.region == .hoenn && p.tier == .t4 && !p.isHidden { $0.dungeons.wins["place.\(p.id)"] = 1 }
        }
        XCTAssertTrue(all.isMet(.wonRegionTier(.hoenn, .t4)))
        for region in DungeonRegion.allCases {
            XCTAssertTrue(DungeonMedals.places(region).allSatisfy { !$0.isHidden }, "\(region)")
        }
    }

    func testNoPlaceOpensWithAHiddenOne() {
        for place in DungeonPlace.all where !place.isHidden {
            let dungeon = DungeonCatalog.dungeon(DungeonID(place: place.id))
            XCTAssertFalse(dungeon.unlocks.contains(.treasureMap), place.id)
        }
        for id in hiddenIDs {
            XCTAssertEqual(DungeonCatalog.dungeon(DungeonID(place: id)).unlocks, [.graduated(6), .treasureMap], id)
        }
    }

    // MARK: The v1 sources

    func testANewT3PlaceFeedsTheKeyAndMapSourcesOfTheLegacyOnes() throws {
        XCTAssertEqual(CompanionStore.victoryExtraOdds(.t3, dungeon: nil).first { $0.item == .legendaryKey }?.percent, 50)
        XCTAssertEqual(CompanionStore.victoryExtraOdds(.t3, dungeon: nil).first { $0.item == .treasureMap }?.percent, 5)
        let id = DungeonID(place: "mtMoon")
        XCTAssertEqual(DungeonCatalog.dungeon(id).tier, .t3)
        var gotKey = false, gotMap = false
        for seed in 1...60 where !(gotKey && gotMap) {
            let s = try store(keys: 0, seed: UInt64(seed)) { st in
                for p in DungeonPlace.all where p.region == .kanto && p.tier < .t3 { st.dungeons.wins["place.\(p.id)"] = 1 }
                st.dungeons.wins[id.rawValue] = 1
            }
            XCTAssertTrue(s.startExpedition(id, team: Array(team.prefix(5))))
            s.changeDungeons { $0.expedition?.phase = .capture(throwsLeft: 3) }
            XCTAssertEqual(s.throwAtBoss(.masterBall), true)
            let items = s.dungeonProgress.lastResult?.loot.items ?? [:]
            gotKey = gotKey || (items[ItemKind.legendaryKey.rawValue] ?? 0) > 0
            gotMap = gotMap || (items[ItemKind.treasureMap.rawValue] ?? 0) > 0
        }
        XCTAssertTrue(gotKey)
        XCTAssertTrue(gotMap)
    }

    // MARK: The card

    func testTheHiddenCardsFitThePopoverInEveryLanguage() throws {
        let available = PopoverMetrics.scrollContentWidth
        for language in AppLanguage.allCases {
            let s = try store(maps: 1, keys: 1)
            s.setLanguage(language)
            let size = NSHostingController(rootView: DungeonCard(store: s, id: faraway) {})
                .sizeThatFits(in: CGSize(width: available, height: 10_000))
            XCTAssertLessThanOrEqual(size.width, available + 0.5, "\(language)")
        }
    }
}
