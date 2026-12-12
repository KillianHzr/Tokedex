import XCTest
@testable import Tokedex

/// The new dungeons' secrets: those of the places table, the same draw as the Legacy Dungeons' (`SecretBosses`).
@MainActor
final class PlaceSecretTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_790_000_000)

    private func store(prepare: (inout CompanionState) -> Void = { _ in }) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "d"
        st.claimedTodayTokensByProvider = ["test": 0]
        st.dex = [6, 9, 3, 25, 143, 130].map { id in
            var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common, caughtAt: now)
            entry.id = "e\(id)"
            return entry
        }
        st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
        st.inventory = [ItemKind.masterBall.rawValue: 2]
        prepare(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("place-secret-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { self.now }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    private func secrets(_ place: String) -> [ExpeditionBoss] { SecretBosses.candidates(DungeonID(place: place)) }

    private func seed(_ id: DungeonID, caught: Set<String> = []) throws -> UInt64 {
        try XCTUnwrap((0..<20_000).lazy.map(UInt64.init).first {
            SecretBosses.draw(id, seed: $0, caught: caught, owned: { _ in false }) != nil
        })
    }

    func testAPlaceWithASecretHasItAndDrawsItOnceInAHundred() throws {
        let silver = DungeonID(place: "mtSilver")
        XCTAssertEqual(secrets("mtSilver").map(\.speciesID), [146])
        XCTAssertEqual(secrets("bellTower").map(\.speciesID), [245])
        XCTAssertEqual(secrets("pewterMuseumOfScience").map(\.speciesID), [380, 381])
        let met = (0..<20_000).compactMap { SecretBosses.draw(silver, seed: UInt64($0), caught: [], owned: { _ in false }) }
        XCTAssertEqual(Double(met.count) / 20_000, 0.01, accuracy: 0.003)
        XCTAssertTrue(met.allSatisfy { $0.boss.speciesID == 146 && !$0.after && !$0.lootOnly && !$0.boss.isShiny })
    }

    func testAPlaceWithoutASecretHasNone() {
        XCTAssertTrue(secrets("viridianForest").isEmpty)
        XCTAssertNil(SecretBosses.draw(DungeonID(place: "viridianForest"), seed: 1, caught: [], owned: { _ in false }))
        let without = DungeonPlace.all.filter { $0.secretBosses.isEmpty }
        XCTAssertFalse(without.isEmpty)
        for place in without { XCTAssertTrue(secrets(place.id).isEmpty, place.id) }
    }

    func testEveryPlaceOfTheTableHasExactlyItsSecrets() {
        for place in DungeonPlace.all {
            let expected = place.secretBosses.map { key -> ExpeditionBoss in
                let species = SpeciesBattleTable.all[key]?.speciesID ?? key
                let form = species == key ? nil : PokemonForm.entries(speciesID: species).first { $0.pokemonID == key }?.form
                return ExpeditionBoss(speciesID: species, form: form, isShiny: false)
            }
            XCTAssertEqual(secrets(place.id), expected, place.id)
        }
        XCTAssertEqual(DungeonPlace.all.filter { !$0.secretBosses.isEmpty }.count, 11)
    }

    func testTheLegacySecretsOfAnHomonymousPlaceDoNotCarryOver() {
        XCTAssertEqual(SecretBosses.candidates(.viridianForest).map(\.speciesID), [251])
        XCTAssertTrue(secrets("viridianForest").isEmpty, "Jade Forest v2 has no Celebi")
        for place in DungeonPlace.all where !place.secretBosses.isEmpty {
            XCTAssertTrue(secrets(place.id).allSatisfy { $0.speciesID != 251 || place.secretBosses.contains(251) })
        }
    }

    func testACaughtSecretNeverComesBack() throws {
        let silver = DungeonID(place: "mtSilver")
        let seed = try seed(silver)
        let key = SecretBosses.key(silver, secrets("mtSilver")[0])
        XCTAssertEqual(key, "place.mtSilver:146")
        XCTAssertNil(SecretBosses.draw(silver, seed: seed, caught: [key], owned: { _ in false }))
        XCTAssertTrue(SecretBosses.left(silver, caught: [key]).isEmpty)
    }

    func testTheEggIsShinyWhenThePlayerOwnsIt() throws {
        let silver = DungeonID(place: "mtSilver")
        let seed = try seed(silver)
        XCTAssertEqual(SecretBosses.draw(silver, seed: seed, caught: [], owned: { $0.speciesID == 146 })?.boss.isShiny, true)
        XCTAssertEqual(SecretBosses.draw(silver, seed: seed, caught: [], owned: { _ in false })?.boss.isShiny, false)
    }

    func testASecretOfAPlaceTakesTheFinalBossAndIsCaughtApart() throws {
        let silver = DungeonID(place: "mtSilver")
        let moltres = secrets("mtSilver")[0]
        let s = try store()
        var e = ExpeditionEngine.start(dungeon: DungeonCatalog.dungeon(silver), team: [], rules: [], teamSize: 0, seed: 9,
                                       cost: 1, berries: [:], revives: [:],
                                       context: ExpeditionContext(tier: .t3, shinyDenominator: 64, now: now), boss: moltres)
        e.secret = SecretEncounter(boss: moltres, foes: nil, after: false, lootOnly: false)
        e.log.append(ExpeditionLogEntry(id: 0, floor: e.floors, date: now,
                                        kind: .bossReached(speciesID: 146, isShiny: false, form: nil, secret: true), isRare: true))
        e.phase = .capture(throwsLeft: 3)
        s.changeDungeons { $0.expedition = e }
        XCTAssertEqual(s.throwAtBoss(.masterBall), true)
        XCTAssertNil(s.expedition)
        XCTAssertEqual(s.dungeonProgress.secretsCaught, ["place.mtSilver:146"])
        XCTAssertFalse(s.dungeonProgress.bossesReached.contains("place.mtSilver:146"))
    }

    func testASecretWithAFormKeepsIt() throws {
        let coronet = DungeonID(place: "coronetHighlands")
        XCTAssertEqual(secrets("coronetHighlands").map(\.speciesID), [483, 484])
        XCTAssertTrue(secrets("coronetHighlands").allSatisfy { $0.form == PokemonForm("origin") })
        XCTAssertEqual(SecretBosses.key(coronet, secrets("coronetHighlands")[0]), "place.coronetHighlands:483:origin")
        let met = try XCTUnwrap((0..<20_000).lazy.compactMap {
            SecretBosses.draw(coronet, seed: UInt64($0), caught: [], owned: { _ in false })
        }.first)
        XCTAssertEqual(met.boss.form, PokemonForm("origin"))
        XCTAssertFalse(met.after)
        XCTAssertNil(met.foes)
    }

    func testArceusIsSecretNowhere() {
        for place in DungeonPlace.all { XCTAssertFalse(secrets(place.id).contains { $0.speciesID == DungeonCatalog.arceusID }, place.id) }
        for id in DungeonCatalog.all { XCTAssertFalse(SecretBosses.candidates(id.id).contains { $0.speciesID == DungeonCatalog.arceusID }, "\(id.id)") }
    }
}
