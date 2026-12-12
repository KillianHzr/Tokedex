import XCTest
@testable import Tokedex

/// The Mid-Boss of the five mixed places (Q60): one among their notables, halfway, fought like a boss.
@MainActor
final class PlaceMidBossTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_790_000_000)
    private let mixed = ["powerPlant", "dragonspiralTower", "ilexForest", "tenCaratHill", "crimsonMirelands"]

    private func graduated(_ id: Int) -> DexEntry {
        var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common, caughtAt: now)
        entry.id = "e\(id)"
        return entry
    }

    private func store(rng: UInt64 = 3, prepare: (inout CompanionState) -> Void = { _ in }) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "d"
        st.claimedTodayTokensByProvider = ["test": 0]
        st.dex = [6, 9, 3, 25, 143, 130].map(graduated)
        st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
        st.dungeons.villainDay = DungeonProgress.challengePeriod(.daily, at: now)
        st.inventory = [ItemKind.legendaryKey.rawValue: 3, ItemKind.masterBall.rawValue: 3]
        prepare(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("place-mid-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { self.now }, fileURL: url, rng: SeededRNG(seed: rng), difficulty: 0.1)
    }

    private func team(hpFactor: Double = 40, statFactor: Double = 3, level: Int = 100) -> [ExpeditionMember] {
        [248, 384, 150, 445, 149, 376].enumerated().compactMap { i, species in
            BattlerSpec.make(id: "m\(i)", speciesID: species, level: level, hpFactor: hpFactor, statFactor: statFactor)
                .map { ExpeditionMember(entryID: "m\(i)", spec: $0) }
        }
    }

    private func start(_ place: String, seed: UInt64 = 9, team: [ExpeditionMember]) -> (Expedition, ExpeditionContext) {
        let dungeon = DungeonCatalog.dungeon(DungeonID(place: place))
        let context = ExpeditionContext(tier: dungeon.tier, shinyDenominator: 64, now: now)
        let e = ExpeditionEngine.start(dungeon: dungeon, team: team, rules: [], teamSize: team.count, seed: seed,
                                       cost: dungeon.floors * 1000, berries: [:], revives: [:], context: context)
        return (e, context)
    }

    private func walk(_ e: inout Expedition, _ context: ExpeditionContext) {
        for _ in 0..<(e.floors * 3) {
            if case .capture = e.phase { return }
            if e.isOver { return }
            ExpeditionEngine.feed(&e, tokens: e.floorCost, context: context)
            if case .awaitingHeal = e.phase { ExpeditionEngine.answerHeal(&e, paid: false, context: context) }
        }
    }

    private func metBosses(_ e: Expedition) -> [(species: Int, floor: Int)] {
        e.log.compactMap { entry in
            if case .bossReached(let species, _, _, _) = entry.kind { return (species, entry.floor) }
            return nil
        }
    }

    func testOnlyTheFiveMixedPlacesHaveMidBosses() {
        let withMid = DungeonPlace.all.filter { !$0.midBosses.isEmpty }.map(\.id)
        XCTAssertEqual(Set(withMid), Set(mixed))
        for place in DungeonPlace.all {
            let dungeon = DungeonCatalog.dungeon(DungeonID(place: place.id))
            XCTAssertEqual(dungeon.midBosses.isEmpty, place.midBosses.isEmpty, place.id)
        }
        for id in DungeonID.legacyIDs + DungeonID.sharedIDs { XCTAssertTrue(DungeonCatalog.dungeon(id).midBosses.isEmpty, "\(id)") }
        XCTAssertEqual(DungeonCatalog.dungeon(DungeonID(place: "crimsonMirelands")).midBosses.count, 1)
        XCTAssertNotNil(DungeonCatalog.dungeon(DungeonID(place: "crimsonMirelands")).bossForms[
            DungeonCatalog.dungeon(DungeonID(place: "crimsonMirelands")).midBosses[0]])
    }

    func testAnExpeditionDrawsOneMidBossAmongTheNotablesAndNoneElsewhere() {
        for place in mixed {
            let notables = Set(DungeonCatalog.dungeon(DungeonID(place: place)).midBosses)
            let drawn = (0..<60).map { start(place, seed: UInt64($0), team: []).0.midBoss }
            XCTAssertTrue(drawn.allSatisfy { $0 != nil && notables.contains($0!.boss.speciesID) }, place)
            XCTAssertTrue(drawn.allSatisfy { !$0!.beaten && !$0!.capturing && !$0!.caught }, place)
            XCTAssertEqual(Set(drawn.map { $0!.boss.speciesID }), notables, place)
        }
        XCTAssertNil(start("viridianForest", team: []).0.midBoss)
        XCTAssertNil(start("mtSilver", team: []).0.midBoss)
    }

    func testTheMidBossWaitsOnTheMiddleFloor() {
        for (place, floors, middle) in [("powerPlant", 12, 6), ("dragonspiralTower", 15, 8)] {
            var (e, context) = start(place, team: team())
            XCTAssertEqual(e.floors, floors)
            let mid = try! XCTUnwrap(e.midBoss).boss
            let final = e.boss
            walk(&e, context)
            XCTAssertEqual(e.phase, .capture(throwsLeft: ExpeditionEngine.captureThrows), place)
            XCTAssertEqual(e.floor, middle, place)
            XCTAssertEqual(metBosses(e).map(\.species), [mid.speciesID], place)
            XCTAssertEqual(metBosses(e).map(\.floor), [middle], place)
            XCTAssertEqual(e.midBoss?.beaten, true)
            XCTAssertEqual(e.midBoss?.capturing, true)
            XCTAssertEqual(e.boss, final, "the final boss is the legendary")
            XCTAssertFalse(e.bossReached, "the final boss is not reached yet")
            XCTAssertEqual(e.log.filter { if case .battle(let b) = $0.kind { return b.kind == .boss }; return false }.count, 1)
        }
    }

    func testAMidBossBeatenLetsTheExpeditionGoOnToItsFinalBoss() {
        var (e, context) = start("powerPlant", team: team())
        walk(&e, context)
        ExpeditionEngine.endMidBossCapture(&e)
        XCTAssertEqual(e.phase, .exploring)
        XCTAssertEqual(e.floor, 7)
        XCTAssertEqual(e.midBoss?.capturing, false)
        walk(&e, context)
        XCTAssertEqual(e.floor, e.floors)
        XCTAssertTrue(e.bossReached)
        XCTAssertEqual(metBosses(e).count, 2)
        XCTAssertEqual(metBosses(e).last?.species, e.boss.speciesID)
        XCTAssertEqual(e.log.filter { if case .battle(let b) = $0.kind { return b.kind == .boss }; return false }.count, 2)
    }

    func testAMidBossLostEndsTheExpedition() {
        var (e, context) = start("powerPlant", team: team(hpFactor: 1, statFactor: 0.05, level: 5))
        e.floor = 6
        ExpeditionEngine.feed(&e, tokens: e.floorCost, context: context)
        XCTAssertEqual(e.phase, .finished(won: false))
        XCTAssertEqual(e.midBoss?.beaten, false)
        XCTAssertEqual(metBosses(e).count, 1)
        XCTAssertFalse(e.bossReached)
    }

    func testTheCaptureOfTheMidBossGivesItsEggAndTheExpeditionGoesOn() throws {
        let s = try store()
        var (e, context) = start("powerPlant", team: team())
        walk(&e, context)
        let mid = try XCTUnwrap(e.midBoss).boss.speciesID
        s.changeDungeons { $0.expedition = e }
        XCTAssertEqual(s.throwAtBoss(.masterBall), true)
        let after = try XCTUnwrap(s.expedition)
        XCTAssertEqual(after.phase, .exploring)
        XCTAssertEqual(after.floor, 7)
        XCTAssertEqual(after.midBoss?.caught, true)
        XCTAssertEqual(after.midBoss?.capturing, false)
        let egg = try XCTUnwrap(after.loot.eggs.first)
        XCTAssertEqual(egg.sourceSpeciesID, mid)
        XCTAssertFalse(s.dungeonProgress.bossesCaught?.contains("place.powerPlant:\(mid)") ?? false, "recorded at the end")
        _ = context
    }

    func testAMidBossBeatenIsInscribedUnderItsPlaceEvenIfTheExpeditionEndsShort() throws {
        let s = try store()
        var (e, context) = start("powerPlant", team: team())
        walk(&e, context)
        let mid = try XCTUnwrap(e.midBoss).boss.speciesID
        s.changeDungeons { $0.expedition = e }
        XCTAssertEqual(s.throwAtBoss(.masterBall), true)
        s.abandonExpedition()
        let progress = s.dungeonProgress
        XCTAssertNil(s.expedition)
        XCTAssertTrue(progress.bossesBeaten.contains("place.powerPlant:\(mid)"))
        XCTAssertTrue(progress.beatInPlace(mid))
        XCTAssertFalse(progress.beat(mid), "a place's boss counts only in its place")
        XCTAssertTrue(progress.bossesCaught?.contains("place.powerPlant:\(mid)") ?? false)
        XCTAssertEqual(progress.wins(DungeonID(place: "powerPlant")), 0)
        XCTAssertFalse(progress.bossesBeaten.contains { $0.hasSuffix(":145") })
        XCTAssertEqual(progress.lastResult?.caught, false, "the final boss was never caught")
        XCTAssertEqual(progress.eggs.count, 1)
        _ = context
    }

    func testAWonExpeditionInscribesBothBossesAndKeepsTheFinalCaptureApart() throws {
        let s = try store()
        var (e, context) = start("powerPlant", team: team())
        walk(&e, context)
        let mid = try XCTUnwrap(e.midBoss).boss.speciesID
        let final = e.boss.speciesID
        s.changeDungeons { $0.expedition = e }
        XCTAssertEqual(s.throwAtBoss(.masterBall), true)
        var again = try XCTUnwrap(s.expedition)
        walk(&again, context)
        s.changeDungeons { $0.expedition = again }
        XCTAssertEqual(s.throwAtBoss(.masterBall), true)
        XCTAssertNil(s.expedition)
        let progress = s.dungeonProgress
        XCTAssertTrue(progress.beatInPlace(mid))
        XCTAssertTrue(progress.beatInPlace(final))
        XCTAssertEqual(progress.wins(DungeonID(place: "powerPlant")), 1)
        XCTAssertEqual(progress.eggs.map(\.sourceSpeciesID).sorted(), [mid, final].sorted())
        XCTAssertEqual(progress.lastResult?.caught, true)
    }

    func testASecretReplacesTheFinalBossNeverTheMidBoss() throws {
        let place = DungeonID(place: "crimsonMirelands")
        let rng = try XCTUnwrap((0..<5_000).lazy.map(UInt64.init).first { n in
            var gen = SeededRNG(seed: n)
            return SecretBosses.draw(place, seed: gen.next() ^ 1, caught: [], owned: { _ in false }) != nil
        })
        let target = try XCTUnwrap(DungeonPlace.all.first { $0.id == "crimsonMirelands" })
        let s = try store(rng: rng) { st in
            for p in DungeonPlace.all where p.region == target.region && p.tier < target.tier { st.dungeons.wins["place.\(p.id)"] = 1 }
        }
        XCTAssertTrue(s.startExpedition(place, team: [6, 9, 3, 25, 143, 130].map { "e\($0)" }))
        let e = try XCTUnwrap(s.expedition)
        let secret = try XCTUnwrap(e.secret)
        XCTAssertFalse(secret.after)
        XCTAssertEqual(e.boss, secret.boss, "the secret waits at the end")
        XCTAssertEqual(e.boss.speciesID, SecretBosses.candidates(place)[0].speciesID)
        let mid = try XCTUnwrap(e.midBoss)
        XCTAssertTrue(DungeonCatalog.dungeon(place).midBosses.contains(mid.boss.speciesID))
        XCTAssertNotEqual(mid.boss, secret.boss)
    }

    func testASaveWithoutTheFieldStillDecodes() throws {
        var (e, _) = start("viridianForest", team: [])
        e.midBoss = nil
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(e)) as? [String: Any])
        XCTAssertNil(json["midBoss"])
        json["midBoss"] = nil
        let decoded = try JSONDecoder().decode(Expedition.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertNil(decoded.midBoss)
        XCTAssertEqual(decoded, e)
        var (mixed, _) = start("powerPlant", team: [])
        mixed.midBoss?.beaten = true
        let round = try JSONDecoder().decode(Expedition.self, from: JSONEncoder().encode(mixed))
        XCTAssertEqual(round.midBoss?.beaten, true)
    }

    func testTheEstimatesDoNotTakeTheMidBossCaptureForTheEnd() throws {
        let members = team()
        let dungeon = DungeonCatalog.dungeon(DungeonID(place: "powerPlant"))
        let odds = DungeonTeamBuilder.reachOdds(team: members, dungeon: dungeon, runs: 3)
        XCTAssertGreaterThan(odds, 0)
        let tally = DungeonTeamBuilder.play(team: members, dungeon: dungeon, run: 0)
        XCTAssertEqual(tally.wins, 1)
        let final = DungeonTeamBuilder.odds(team: members, dungeon: dungeon, runs: 3)
        XCTAssertFalse(final.wonRuns.isEmpty)
        XCTAssertTrue(final.wonRuns.allSatisfy { $0.boss.speciesID == 145 })
    }
}
