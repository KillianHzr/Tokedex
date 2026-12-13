import XCTest
@testable import Tokedex

/// Q28: an Unown drawn in a v2 place comes in a form the player lacks, then at random.
@MainActor
final class PlaceUnownTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_790_000_000)
    private let alph = DungeonID(place: "ruinsOfAlph")
    private var letters: [PokemonForm] { PokemonForm.forms(speciesID: 201) }

    private func context(owned: Set<PokemonForm>) -> ExpeditionContext {
        var context = ExpeditionContext(tier: .t1, shinyDenominator: 64, now: now)
        context.ownedUnownForms = owned
        return context
    }

    private func start(_ id: DungeonID, owned: Set<PokemonForm>, seed: UInt64) -> Expedition {
        let dungeon = DungeonCatalog.dungeon(id)
        return ExpeditionEngine.start(dungeon: dungeon, team: [], rules: [], teamSize: 1, seed: seed, cost: 1000,
                                      berries: [:], revives: [:], context: context(owned: owned))
    }

    private func store(owning forms: [PokemonForm]) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "d"
        st.claimedTodayTokensByProvider = ["test": 0]
        st.dex = forms.enumerated().map { i, form in
            var entry = DexEntry(baseID: 201, finalID: 201, chainOrder: [201], rarity: .common, caughtAt: now)
            entry.id = "u\(i)"
            entry.form = form
            return entry
        }
        st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("place-unown-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { self.now }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    func testTheBossComesInAMissingFormUntilNoneIsLeft() {
        let owned = Set(letters.dropLast(2))
        for seed in 1...40 {
            let form = start(alph, owned: owned, seed: UInt64(seed)).boss.form
            XCTAssertNotNil(form)
            XCTAssertFalse(owned.contains(form!), "seed \(seed)")
        }
        let everyLetter = Set((1...200).compactMap { start(alph, owned: Set(letters), seed: UInt64($0)).boss.form })
        XCTAssertGreaterThan(everyLetter.count, 5)
    }

    func testTheLegacyDungeonsAreUntouched() {
        let boss = start(.ruinsOfAlph, owned: [], seed: 5).boss
        XCTAssertNil(boss.form)
    }

    func testWildUnownsComeInMissingFormsAndNeverTwiceTheSameInABattle() {
        let owned = Set(letters.dropLast(3))
        let dungeon = DungeonCatalog.dungeon(alph)
        var seen = 0
        for seed in 1...300 {
            var random = BattleRandom(seed: UInt64(seed))
            let foes = ExpeditionEngine.drawFoes(count: 6, kind: .horde, dungeon: dungeon, tier: .t1, context: context(owned: owned),
                                                 random: &random)
            let unowns = foes.filter { $0.speciesID == 201 }
            seen += unowns.count
            for foe in unowns { XCTAssertFalse(owned.contains(foe.form!)) }
            XCTAssertEqual(Set(unowns.compactMap(\.form)).count, unowns.count)
        }
        XCTAssertGreaterThan(seen, 0)
    }

    func testAnotherSpeciesKeepsItsForm() {
        var random = BattleRandom(seed: 4)
        let dungeon = DungeonCatalog.dungeon(alph)
        let foes = ExpeditionEngine.drawFoes(count: 6, kind: .horde, dungeon: dungeon, tier: .t1, context: context(owned: []), random: &random)
        for foe in foes where foe.speciesID != 201 { XCTAssertNil(foe.form) }
    }

    func testTheStoreHandsTheFormsItKnowsAndLegacyGetsNone() throws {
        let store = try store(owning: [letters[0], letters[3]])
        XCTAssertEqual(store.ownedUnownForms(for: DungeonCatalog.dungeon(alph)), [letters[0], letters[3]])
        XCTAssertEqual(store.ownedUnownForms(for: DungeonCatalog.dungeon(.ruinsOfAlph)), [])
    }

    func testACaughtMissingFormGivesItsOwnEggEvenWhenTheSpeciesIsOwned() throws {
        let store = try store(owning: [letters[0]])
        let fresh = ExpeditionBoss(speciesID: 201, form: letters[5], isShiny: false)
        let known = ExpeditionBoss(speciesID: 201, form: letters[0], isShiny: false)
        XCTAssertEqual(store.bossReward(for: fresh, in: alph), .ownEgg)
        XCTAssertEqual(store.bossReward(for: known, in: alph), .tierEgg)
    }

    func testTheEggOfACaughtBossKeepsItsForm() {
        var e = start(alph, owned: Set(letters.dropLast(1)), seed: 7)
        e.phase = .capture(throwsLeft: 3)
        var caught = false
        for _ in 0..<3 where !caught {
            caught = ExpeditionEngine.throwBall(&e, ball: .masterBall, context: context(owned: []))
        }
        XCTAssertTrue(caught)
        XCTAssertEqual(e.loot.eggs.first?.form, letters.last)
    }
}
