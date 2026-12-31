import XCTest
@testable import Tokedex

private struct DiscardProvider: PokeProviding {
    func baseSpeciesIndex() async throws -> [BaseSpecies] { [BaseSpecies(id: 16, captureRate: 255)] }
    func baseSpecies(id: Int) async throws -> BaseSpecies? { BaseSpecies(id: id, captureRate: 255) }
    func line(baseSpeciesID id: Int) async throws -> EvoLine {
        EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []), rarity: .common, names: [:])
    }
}

/// The Bag's bin (issue #286) and the Costume Eggs that can never hatch again (issue #283).
@MainActor
final class DiscardTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_798_632_000)

    private func store(_ prepare: (inout CompanionState) -> Void) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "2026-12-31"
        st.factorCostumeEggsGiven = true
        prepare(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("discard-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return CompanionStore(provider: DiscardProvider(), clock: { self.now }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    /// Graduated records wearing every costume of the month.
    private func wearers(month: Int) -> [DexEntry] {
        CostumeCatalog.lot(month: month).enumerated().map { i, entry in
            var record = DexEntry(baseID: SpeciesInfo.baseID(of: entry.speciesID), finalID: entry.speciesID,
                                  chainOrder: [entry.speciesID], rarity: .common, caughtAt: now)
            record.id = "c\(i)"
            record.form = entry.form
            record.costume = entry.code
            return record
        }
    }

    func testItemsUsedUpAreThrownAwayByTheirCount() throws {
        let s = try store { $0.inventory = ["rareEgg": 6, "shinyCharm": 1]; $0.nextEggs = [.item(.rareEgg)] }
        XCTAssertEqual(s.discardableCount(.item(.rareEgg)), 6)
        XCTAssertTrue(s.discard(.item(.rareEgg), count: 2))
        XCTAssertEqual(s.itemCount(.rareEgg), 4)
        XCTAssertEqual(s.state.nextEggs, [.item(.rareEgg)], "one is left to incubate")
        XCTAssertTrue(s.discard(.item(.rareEgg), count: 99))
        XCTAssertEqual(s.itemCount(.rareEgg), 0)
        XCTAssertEqual(s.state.nextEggs, [])
        XCTAssertFalse(s.discard(.item(.rareEgg), count: 1))
        XCTAssertFalse(s.discard(.item(.shinyCharm), count: 1), "kept for good")
        XCTAssertEqual(s.itemCount(.shinyCharm), 1)
    }

    /// Thrown away, an egg was used on no hatch: the hatches from before the record do not get it.
    func testAnEggThrownAwayWasNotUsed() throws {
        let s = try store { $0.inventory = ["halloweenEgg": 1]; $0.claimedEventEggs = ["halloween@2026"] }
        XCTAssertEqual(EggStock.used(in: s.state)[.event(.halloween, key: nil)], 0)
        XCTAssertTrue(s.discard(.item(.halloweenEgg), count: 1))
        XCTAssertEqual(EggStock.used(in: s.state)[.event(.halloween, key: nil)], 0)
    }

    /// One Fossil Egg per line missing, most of which hatch from nothing else: thrown away, the line was lost.
    func testTheFossilAndTypeNullEggsAreKept() throws {
        let s = try store { $0.inventory = ["fossilEgg": 2, "typeNullEgg": 1] }
        for kind in [ItemKind.fossilEgg, .typeNullEgg] {
            let held = s.itemCount(kind)
            XCTAssertEqual(s.discardableCount(.item(kind)), 0)
            XCTAssertFalse(s.discard(.item(kind), count: 1))
            XCTAssertEqual(s.itemCount(kind), held)
        }
    }

    func testAnEggWonOnceIsNeverThrownAway() throws {
        let egg = DungeonEgg(id: "x", baseID: 144, form: nil, isShiny: true, sourceSpeciesID: 144)
        let s = try store { $0.dungeons.eggs = [egg] }
        XCTAssertFalse(s.discard(.dungeon(id: "x"), count: 1))
        XCTAssertEqual(s.dungeonProgress.eggs, [egg])
    }

    func testOnlyTheSeasonChosenLosesItsEggs() throws {
        let s = try store { $0.costumeEggs = [CostumeEgg(month: 10), CostumeEgg(month: 12), CostumeEgg(month: 10)] }
        XCTAssertTrue(s.discard(.costume(month: 10), count: 1))
        XCTAssertEqual(s.state.costumeEggs.map(\.month).sorted(), [10, 12])
        XCTAssertTrue(s.discard(.costume(month: 10), count: 5))
        XCTAssertEqual(s.state.costumeEggs.map(\.month), [12])
    }

    func testACompletedSeasonsEggsLeaveTheBag() throws {
        let s = try store {
            $0.dex = self.wearers(month: 10)
            $0.costumeEggs = [CostumeEgg(month: 10), CostumeEgg(month: 12)]
            $0.eggChain = .costume(month: 10)
        }
        XCTAssertEqual(s.ownedCostumeKeys().all.isSuperset(of: CostumeCatalog.lot(month: 10).map(\.key)), true)
        XCTAssertEqual(s.state.costumeEggs.map(\.month), [12])
        XCTAssertNil(s.state.eggChain)
    }

    /// One costume short, its species not graduated or its Pokémon still raised: the egg may hatch again.
    func testALockedEggStaysWhileACostumeIsMissing() throws {
        let s = try store {
            $0.dex = Array(self.wearers(month: 10).dropLast())
            $0.costumeEggs = [CostumeEgg(month: 10)]
        }
        XCTAssertEqual(s.state.costumeEggs.count, 1)
    }
}
