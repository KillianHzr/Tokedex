import XCTest
@testable import Tokedex

/// A secret met and not caught joins its dungeon's boss pool (the owner, 2026-12-14: "when we came across a secret boss,
/// if we don't catch it, it must enter the dungeon's official pool and have as much chance to appear as the other
/// bosses"): n regular bosses and m such secrets are drawn 1/(n+m) each.
@MainActor
final class SecretBossPoolTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_790_000_000)
    private let draws = 20_000
    private let none: (ExpeditionBoss) -> Bool = { _ in false }

    private func graduated(_ id: Int) -> DexEntry {
        var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common, caughtAt: now)
        entry.id = "e\(id)"
        return entry
    }

    private var strong: [DexEntry] { [6, 9, 3, 25, 143, 130].map { graduated($0) } }

    private func store(inventory: [ItemKind: Int] = [:], prepare: (inout CompanionState) -> Void = { _ in }) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "d"
        st.claimedTodayTokensByProvider = ["test": 0]
        st.dex = strong
        st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
        st.inventory = Dictionary(uniqueKeysWithValues: inventory.map { ($0.key.rawValue, $0.value) })
        prepare(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("secret-pool-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { self.now }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    private func share(_ id: DungeonID, regular n: Int, met: Set<String>, caught: Set<String> = []) -> [SecretEncounter] {
        (0..<UInt64(draws)).compactMap {
            SecretBosses.poolDraw(id, seed: $0, regularBosses: n, met: met, caught: caught, owned: none)
        }
    }

    /// Four regular bosses and a met secret: it comes one time in five, in the boss's place, not as a 1/100 roll.
    func testAMetSecretIsDrawnLikeEachRegularBoss() {
        let n = DungeonCatalog.dungeon(.viridianForest).bosses.count
        let hits = share(.viridianForest, regular: n, met: ["viridianForest:251"])
        XCTAssertEqual(Double(hits.count) / Double(draws), 1 / Double(n + 1), accuracy: 0.015)
        XCTAssertTrue(hits.allSatisfy { $0.boss.speciesID == 251 && !$0.after && !$0.lootOnly })
        // A pool of one regular boss: one time in two.
        XCTAssertEqual(Double(share(.viridianForest, regular: 1, met: ["viridianForest:251"]).count) / Double(draws), 0.5,
                       accuracy: 0.015)
    }

    /// Owned: its egg comes shiny, as for a 1/100 secret.
    func testAPoolSecretOwnedComesShiny() throws {
        let seed = try XCTUnwrap((0..<UInt64(draws)).first {
            SecretBosses.poolDraw(.viridianForest, seed: $0, regularBosses: 2, met: ["viridianForest:251"], caught: [], owned: none) != nil
        })
        let owned = SecretBosses.poolDraw(.viridianForest, seed: seed, regularBosses: 2, met: ["viridianForest:251"], caught: [],
                                          owned: { _ in true })
        XCTAssertEqual(owned?.boss.isShiny, true)
    }

    /// The trio follows Arceus with the weight of one more entry, never in his place, its three at once.
    func testTheMetTrioFollowsArceusAsOneEntry() {
        let met: Set<String> = ["hallOfOrigin:483:origin", "hallOfOrigin:484:origin", "hallOfOrigin:487:origin"]
        let hits = share(.hallOfOrigin, regular: 1, met: met)
        XCTAssertEqual(Double(hits.count) / Double(draws), 0.5, accuracy: 0.015, "one entry beside Arceus: 1/2")
        XCTAssertTrue(hits.allSatisfy { $0.after && $0.foes == SecretBosses.trinity })
        // Three entries would make 3/4: the trio is one.
        XCTAssertEqual(Set(hits.map(\.boss.speciesID)), [483, 484, 487], "any of the three to catch")
        // Two regular bosses: 1/3.
        XCTAssertEqual(Double(share(.hallOfOrigin, regular: 2, met: met).count) / Double(draws), 1.0 / 3, accuracy: 0.015)
    }

    /// Mt. Coronet: only the lake met joins, each met one its own entry.
    func testOnlyTheLakeMetJoinsCoronet() {
        let n = DungeonCatalog.dungeon(.mtCoronet).bosses.count
        let one = share(.mtCoronet, regular: n, met: ["mtCoronet:481"])
        XCTAssertEqual(Double(one.count) / Double(draws), 1 / Double(n + 1), accuracy: 0.012)
        XCTAssertTrue(one.allSatisfy { $0.boss.speciesID == 481 })
        let two = share(.mtCoronet, regular: n, met: ["mtCoronet:481", "mtCoronet:482"])
        XCTAssertEqual(Double(two.count) / Double(draws), 2 / Double(n + 2), accuracy: 0.015)
        XCTAssertEqual(Set(two.map(\.boss.speciesID)), [481, 482])
        let each = Dictionary(grouping: two, by: \.boss.speciesID).mapValues(\.count)
        XCTAssertEqual(Double(each[481] ?? 0) / Double(draws), 1 / Double(n + 2), accuracy: 0.012)
    }

    /// Caught, it leaves the pool for good; never met, it is not in it.
    func testCaughtLeavesAndUnmetIsNotThere() {
        let met: Set<String> = ["viridianForest:251"]
        XCTAssertTrue(share(.viridianForest, regular: 2, met: met, caught: met).isEmpty)
        XCTAssertTrue(share(.viridianForest, regular: 2, met: []).isEmpty)
        XCTAssertEqual(SecretBosses.inPool(.viridianForest, met: met, caught: []).map(\.speciesID), [251])
        XCTAssertTrue(SecretBosses.inPool(.viridianForest, met: met, caught: met).isEmpty)
        XCTAssertTrue(SecretBosses.inPool(.viridianForest, met: [], caught: []).isEmpty)
        // A dungeon with no secret never has one in its pool, whatever the record says.
        XCTAssertTrue(SecretBosses.inPool(.daily, met: ["daily:1"], caught: []).isEmpty)
    }

    /// The 1/100 roll goes on for those never met only; a secret in the pool is no longer part of it.
    func testTheHundredRollLeavesThePoolOut() throws {
        let met: Set<String> = ["mtCoronet:480"]
        let rolled = (0..<UInt64(draws)).compactMap { SecretBosses.draw(.mtCoronet, seed: $0, caught: [], met: met, owned: none) }
        XCTAssertEqual(Double(rolled.count) / Double(draws), 0.01, accuracy: 0.003)
        XCTAssertTrue(rolled.allSatisfy { $0.boss.speciesID != 480 })
        XCTAssertEqual(SecretBosses.unmet(.mtCoronet, met: met, caught: []).map(\.speciesID), [481, 482])
        XCTAssertTrue(SecretBosses.unmet(.viridianForest, met: ["viridianForest:251"], caught: []).isEmpty)
        // All met, none caught: nothing left to roll.
        XCTAssertNil((0..<UInt64(draws)).lazy.compactMap {
            SecretBosses.draw(.viridianForest, seed: $0, caught: [], met: ["viridianForest:251"], owned: self.none)
        }.first)
    }

    /// With no secret in the pool nothing changes: no pool draw, the 1/100 roll as it was, every seed.
    func testEmptyPoolChangesNothing() {
        for seed in 0..<UInt64(5_000) {
            for id in [DungeonID.viridianForest, .mtCoronet, .hallOfOrigin] {
                XCTAssertNil(SecretBosses.poolDraw(id, seed: seed, regularBosses: 3, met: [], caught: [], owned: none))
                let old = SecretBosses.draw(id, seed: seed, caught: [], owned: none)
                XCTAssertEqual(SecretBosses.draw(id, seed: seed, caught: [], met: [], owned: none), old)
            }
        }
    }

    /// Through the store: a met secret comes as a secret in the boss's place, its capture gives the Secret Egg and the
    /// records of a 1/100 one; once caught it does not come back.
    func testAPoolSecretIsCaughtLikeAHundredthOne() throws {
        let key = "viridianForest:251"
        let s = try store(inventory: [.masterBall: 1, .legendaryKey: 150]) { $0.dungeons.secretsMet = [key] }
        let team = strong.prefix(3).map(\.id)
        var found = false
        for _ in 0..<80 {
            XCTAssertTrue(s.startExpedition(.viridianForest, team: team))
            if s.expedition?.secret != nil { found = true; break }
            s.abandonExpedition()
        }
        XCTAssertTrue(found, "one in a few: met in 80 departures")
        let secret = try XCTUnwrap(s.expedition?.secret)
        XCTAssertEqual(secret.boss.speciesID, 251)
        XCTAssertFalse(secret.after)
        XCTAssertEqual(s.expedition?.boss.speciesID, 251)
        XCTAssertNil(s.expedition?.bossReward)
        s.changeDungeons {
            $0.expedition?.log.append(ExpeditionLogEntry(id: 0, floor: 5, date: self.now,
                                                         kind: .bossReached(speciesID: 251, isShiny: false, form: nil, secret: true),
                                                         isRare: true))
            $0.expedition?.phase = .capture(throwsLeft: 3)
        }
        XCTAssertEqual(s.throwAtBoss(.masterBall), true)
        let progress = s.dungeonProgress
        XCTAssertTrue(progress.secretsCaught.contains(key))
        XCTAssertFalse(progress.bossesReached.contains("viridianForest:251"), "none of the dungeon's own records")
        XCTAssertTrue(progress.eggs.contains { $0.sourceSpeciesID == 251 && $0.isSecret == true })
        // Caught: it never comes back, in the pool nor by the roll.
        for _ in 0..<40 {
            XCTAssertTrue(s.startExpedition(.viridianForest, team: team))
            XCTAssertNil(s.expedition?.secret)
            s.abandonExpedition()
        }
    }
}
