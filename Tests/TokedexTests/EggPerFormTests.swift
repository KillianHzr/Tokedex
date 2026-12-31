import XCTest
@testable import Tokedex

/// Q69, Q78: a legendary boss's egg is won once per species in its form, and its shiny reads by form too.
@MainActor
final class EggPerFormTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private let galar = PokemonForm("galar")
    private let origin = PokemonForm("origin")
    private let dynaTree = DungeonID(place: "dynaTreeHill")

    private func entry(_ id: Int, form: PokemonForm? = nil, shiny: Bool = false) -> DexEntry {
        var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common, caughtAt: now)
        entry.id = "e\(id)\(form?.rawValue ?? "")"
        entry.form = form
        entry.isShiny = shiny
        return entry
    }

    private func store(extra: [DexEntry] = [], keys: Int = 0, prepare: (inout CompanionState) -> Void = { _ in }) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "d"
        st.claimedTodayTokensByProvider = ["test": 0]
        st.dex = [395, 400, 419, 457, 418, 456].map { entry($0) } + extra
        st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
        st.dungeons.villainDay = DungeonProgress.challengePeriod(.daily, at: now)
        st.dungeons.catalog = .new
        if keys > 0 { st.inventory[ItemKind.legendaryKey.rawValue] = keys }
        prepare(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("egg-form-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { self.now }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    private func opened(_ st: inout CompanionState) {
        for p in DungeonPlace.all where p.region == .galar && p.tier < .t4 { st.dungeons.wins["place.\(p.id)"] = 1 }
    }

    func testTheEggOfEachFormIsWonIndependently() throws {
        let base = try store { $0.dungeons.legendaryEggsWon = [146] }
        XCTAssertEqual(base.bossReward(146), .lootOnly)
        XCTAssertEqual(base.bossReward(146, form: galar), .ownEgg)
        let form = try store { $0.dungeons.legendaryFormsWon = ["146:galar"] }
        XCTAssertEqual(form.bossReward(146), .ownEgg)
        XCTAssertEqual(form.bossReward(146, form: galar), .lootOnly)
        XCTAssertEqual(form.bossReward(484, form: origin), .ownEgg)
        let origins = try store { $0.dungeons.legendaryFormsWon = ["483:origin", "484:origin"] }
        XCTAssertEqual(origins.bossReward(483, form: origin), .lootOnly)
        XCTAssertEqual(origins.bossReward(484, form: origin), .lootOnly)
        XCTAssertEqual(origins.bossReward(483), .ownEgg)
    }

    func testAWonEggIsRecordedForItsFormOnly() {
        var progress = DungeonProgress()
        progress.markLegendaryEggWon(144, form: galar)
        progress.markLegendaryEggWon(145, form: nil)
        progress.markLegendaryEggWon(146, form: PokemonForm.forms(speciesID: 146).first)
        XCTAssertEqual(progress.legendaryFormsWon, ["144:galar"])
        XCTAssertEqual(progress.legendaryEggsWon, [145, 146])
        XCTAssertTrue(progress.wonLegendaryEgg(144, form: galar))
        XCTAssertFalse(progress.wonLegendaryEgg(144, form: nil))
    }

    func testAnEggInTheBagOrIncubatingCountsForItsFormOnly() throws {
        let bagged = DungeonEgg(id: "a", baseID: 146, form: nil, isShiny: false, sourceSpeciesID: 146)
        let baggedGalar = DungeonEgg(id: "b", baseID: 146, form: galar, isShiny: false, sourceSpeciesID: 146)
        let s = try store { $0.dungeons.eggs = [bagged] }
        XCTAssertTrue(s.hasWonLegendaryEgg(146))
        XCTAssertFalse(s.hasWonLegendaryEgg(146, form: galar))
        XCTAssertEqual(s.bossReward(146, form: galar), .ownEgg)
        let g = try store { $0.dungeons.eggs = [baggedGalar] }
        XCTAssertFalse(g.hasWonLegendaryEgg(146))
        XCTAssertTrue(g.hasWonLegendaryEgg(146, form: galar))
        let incubating = try store { $0.active = nil; $0.eggFromDungeon = baggedGalar }
        XCTAssertTrue(incubating.hasWonLegendaryEgg(146, form: galar))
        XCTAssertFalse(incubating.hasWonLegendaryEgg(146))
    }

    func testTheShinyReadsByForm() throws {
        let shinyBase = try store(extra: [entry(146, shiny: true)])
        XCTAssertEqual(shinyBase.bossReward(146), .legendaryEgg)
        XCTAssertEqual(shinyBase.bossReward(146, form: galar), .ownEgg)
        let shinyGalar = try store(extra: [entry(146, form: galar, shiny: true)])
        XCTAssertEqual(shinyGalar.bossReward(146, form: galar), .legendaryEgg)
        XCTAssertEqual(shinyGalar.bossReward(146), .ownEgg)
    }

    func testTheBossComesShinyForTheFormTheyHave() throws {
        let owned = try store(extra: [146, 144, 145].map { entry($0, form: galar) }, keys: 1) { opened(&$0) }
        XCTAssertTrue(owned.startExpedition(dynaTree, team: ["e395", "e400", "e419", "e457", "e418", "e456"]))
        XCTAssertEqual(owned.expedition?.boss.isShiny, true)
        let baseOnly = try store(extra: [146, 144, 145].map { entry($0) }, keys: 1) { opened(&$0) }
        XCTAssertTrue(baseOnly.startExpedition(dynaTree, team: ["e395", "e400", "e419", "e457", "e418", "e456"]))
        XCTAssertNotEqual(baseOnly.expedition?.boss.isShiny, true, "owning Moltres says nothing of Galarian Moltres")
    }

    func testTheDeparturePromisesTheEggOfTheBossForm() throws {
        let s = try store(keys: 1) { opened(&$0); $0.dungeons.legendaryEggsWon = [144, 145, 146] }
        XCTAssertTrue(s.startExpedition(dynaTree, team: ["e395", "e400", "e419", "e457", "e418", "e456"]))
        XCTAssertNil(s.expedition?.bossReward, "its own egg: the base forms' are won, not this one")
        XCTAssertTrue(s.mayMeetALegendary(dynaTree, boss: nil))
        let won = try store(keys: 1) { opened(&$0); $0.dungeons.legendaryFormsWon = ["144:galar", "145:galar", "146:galar"] }
        XCTAssertTrue(won.startExpedition(dynaTree, team: ["e395", "e400", "e419", "e457", "e418", "e456"]))
        XCTAssertEqual(won.expedition?.bossReward, .lootOnly)
        XCTAssertFalse(won.mayMeetALegendary(dynaTree, boss: nil))
    }

    func testCatchingAFormBossWinsThatFormsEggOnly() throws {
        let s = try store { opened(&$0); $0.inventory[ItemKind.masterBall.rawValue] = 1 }
        let team = [248, 384, 150, 445, 149, 376].enumerated().compactMap { i, species -> ExpeditionMember? in
            BattlerSpec.make(id: "m\(i)", speciesID: species, level: 100, hpFactor: 40, statFactor: 3)
                .map { ExpeditionMember(entryID: "m\(i)", spec: $0) }
        }
        let context = ExpeditionContext(tier: .t4, shinyDenominator: 64, now: now)
        let boss = ExpeditionBoss(speciesID: 146, form: galar, isShiny: false)
        var e = ExpeditionEngine.start(dungeon: DungeonCatalog.dungeon(dynaTree), team: team, rules: [], teamSize: 6, seed: 9,
                                       cost: 1, berries: [:], revives: [:], context: context, boss: boss)
        e.log.append(ExpeditionLogEntry(id: 0, floor: e.floors, date: now, kind: .bossReached(speciesID: 146, isShiny: false, form: galar),
                                        isRare: true))
        e.phase = .capture(throwsLeft: 3)
        s.changeDungeons { $0.expedition = e }
        XCTAssertEqual(s.throwAtBoss(.masterBall), true)
        XCTAssertEqual(s.dungeonProgress.legendaryFormsWon, ["146:galar"])
        XCTAssertTrue(s.dungeonProgress.legendaryEggsWon.isEmpty)
        XCTAssertEqual(s.bossReward(146), .ownEgg)
        XCTAssertEqual(s.bossReward(146, form: galar), .lootOnly)
    }

    func testChenWantsABossWhoseFormIsMissing() throws {
        let hasBase = try store(extra: [entry(146)])
        XCTAssertFalse(hasBase.oakWantsBoss(146))
        XCTAssertTrue(hasBase.oakWantsBoss(146, form: galar))
        let hasGalar = try store(extra: [entry(146, form: galar)])
        XCTAssertFalse(hasGalar.oakWantsBoss(146, form: galar))
        XCTAssertTrue(hasGalar.oakWantsBoss(146))
    }

    func testASaveFromBeforeReadsBackWithoutLoss() throws {
        var progress = DungeonProgress()
        progress.legendaryEggsWon = [144, 483]
        let old = try JSONEncoder().encode(progress)
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: old) as? [String: Any])
        json.removeValue(forKey: "legendaryFormsWon")
        let before = try JSONDecoder().decode(DungeonProgress.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertEqual(before.legendaryEggsWon, [144, 483])
        XCTAssertTrue(before.legendaryFormsWon.isEmpty)
        XCTAssertTrue(before.wonLegendaryEgg(144, form: nil))
        XCTAssertFalse(before.wonLegendaryEgg(144, form: galar))
    }

    func testASaveWithFormEggsReadsBackAndKeepsTheBaseOnesWhereAnOlderBuildReadsThem() throws {
        var progress = DungeonProgress()
        progress.legendaryEggsWon = [144]
        progress.legendaryFormsWon = ["144:galar", "483:origin"]
        let data = try JSONEncoder().encode(progress)
        XCTAssertEqual(try JSONDecoder().decode(DungeonProgress.self, from: data), progress)
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertEqual(json["legendaryEggsWon"] as? [Int], [144])
        json["legendaryFormsWon"] = "garbage"
        let damaged = try JSONDecoder().decode(DungeonProgress.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertEqual(damaged.legendaryEggsWon, [144])
        XCTAssertTrue(damaged.legendaryFormsWon.isEmpty)
    }
}
