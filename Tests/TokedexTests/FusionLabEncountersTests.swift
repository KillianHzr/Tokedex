import XCTest
@testable import Tokedex

private struct AnyLineProvider: PokeProviding {
    func line(baseSpeciesID: Int) async throws -> EvoLine {
        EvoLine(baseID: baseSpeciesID, tree: EvoNode(speciesID: baseSpeciesID, children: []), rarity: .common, names: [:])
    }
    func baseSpeciesIndex() async throws -> [BaseSpecies] { [BaseSpecies(id: 1, captureRate: 45)] }
    func baseSpecies(id: Int) async throws -> BaseSpecies? { BaseSpecies(id: id, captureRate: 45) }
}

/// Everything met in a Fusion Dungeon is a fusion of two species of its region, one with itself possible (F19, F20).
@MainActor
final class FusionLabEncountersTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private let regions = ["kanto", "johto", "hoenn", "sinnoh", "unova"]

    private func team() -> [ExpeditionMember] {
        [248, 384, 150, 445, 149, 376].enumerated().compactMap { i, species in
            BattlerSpec.make(id: "m\(i)", speciesID: species, level: 100, hpFactor: 40, statFactor: 3)
                .map { ExpeditionMember(entryID: "m\(i)", spec: $0) }
        }
    }

    private func walked(_ id: DungeonID, seed: UInt64, shiny: Int = 64) -> Expedition {
        let dungeon = DungeonCatalog.dungeon(id)
        let context = ExpeditionContext(tier: dungeon.tier, shinyDenominator: shiny, now: now)
        var e = ExpeditionEngine.start(dungeon: dungeon, team: team(), rules: [], teamSize: 6, seed: seed,
                                       cost: dungeon.floors * 1000, berries: [:], revives: [:], context: context)
        for _ in 0..<(e.floors * 3) {
            if e.isOver { break }
            if case .capture = e.phase { break }
            ExpeditionEngine.feed(&e, tokens: e.floorCost, context: context)
            if case .awaitingHeal = e.phase { ExpeditionEngine.answerHeal(&e, paid: false, context: context) }
        }
        return e
    }

    func testEveryFoeFusesTwoSpeciesOfTheRegion() {
        for region in regions {
            let id = DungeonID(fusionLab: region)
            let dungeon = DungeonCatalog.dungeon(id)
            let context = ExpeditionContext(tier: dungeon.tier, shinyDenominator: 64, now: now)
            var selfFusions = 0
            defer { XCTAssertGreaterThan(selfFusions, 0, region) }
            for kind in [ExpeditionEventKind.wild, .horde, .trainer] {
                for seed in 0..<150 as Range<UInt64> {
                    var random = BattleRandom(seed: seed)
                    let foes = ExpeditionEngine.drawFoes(count: 5, kind: kind, dungeon: dungeon, tier: dungeon.tier,
                                                         context: context, random: &random)
                    XCTAssertEqual(foes.count, 5)
                    for foe in foes {
                        guard let fusion = foe.fusion else { return XCTFail("\(region) \(kind) \(seed): not a fusion") }
                        if fusion.head == fusion.body { selfFusions += 1 }
                        XCTAssertTrue(dungeon.wild.contains(fusion.head) && dungeon.wild.contains(fusion.body))
                    }
                }
            }
        }
    }

    func testTheLostPokemonIsAFusionOfTwoWilds() {
        for region in regions {
            let id = DungeonID(fusionLab: region)
            let wild = DungeonCatalog.dungeon(id).wild
            var lost = 0
            for seed in 1...40 as ClosedRange<UInt64> {
                for entry in walked(id, seed: seed).log {
                    guard case .lost(let head, _, _, let body) = entry.kind else { continue }
                    lost += 1
                    guard let other = body else { return XCTFail("\(region) \(seed): a lost Pokémon without its body") }
                    XCTAssertTrue(wild.contains(head) && wild.contains(other))
                }
            }
            XCTAssertGreaterThan(lost, 0, region)
        }
    }

    func testTheShinyIsAShinyFusionAndItsCaptureGivesThatExactEgg() {
        let id = DungeonID(fusionLab: "hoenn")
        let wild = DungeonCatalog.dungeon(id).wild
        var caught = 0
        var missed = 0
        for seed in 1...60 as ClosedRange<UInt64> {
            let e = walked(id, seed: seed, shiny: 1)
            let eggs = e.loot.eggs
            for entry in e.log {
                guard case .shiny(let head, let didCatch, let body) = entry.kind else { continue }
                guard let body else { return XCTFail("a shiny met without its body") }
                XCTAssertTrue(wild.contains(head) && wild.contains(body))
                let key = FusionKey(head: head, body: body)
                if didCatch {
                    caught += 1
                    let egg = eggs.first { $0.id == "egg-\(e.seed)-\(entry.floor)" }
                    XCTAssertEqual(egg?.fusion, key)
                    XCTAssertEqual(egg?.isShiny, true)
                    XCTAssertEqual(egg?.baseID, head)
                    XCTAssertEqual(egg?.sourceSpeciesID, head)
                    XCTAssertEqual(egg?.eggKind, egg?.fusion.map { .fusion(.types(head: $0.head, body: $0.body)) })
                    XCTAssertEqual(egg?.isLegendary, false)
                } else {
                    missed += 1
                    XCTAssertNil(eggs.first { $0.id == "egg-\(e.seed)-\(entry.floor)" })
                }
            }
        }
        XCTAssertGreaterThan(caught, 0)
        XCTAssertGreaterThan(missed, 0)
    }

    func testTheCinnabarLabOfTheOldCatalogKeepsItsEvents() {
        var lost = 0
        for seed in 1...40 as ClosedRange<UInt64> {
            for entry in walked(.cinnabarLab, seed: seed, shiny: 1).log {
                switch entry.kind {
                case .lost(_, _, _, let body), .shiny(_, _, let body):
                    lost += 1
                    XCTAssertNil(body)
                default: break
                }
            }
        }
        XCTAssertGreaterThan(lost, 0)
    }

    func testAJournalFromBeforeStillDecodes() throws {
        let old = #"{"lost":{"speciesID":25,"percent":12,"loot":{"candies":0,"items":{},"eggs":[]}}}"#
        let shiny = #"{"shiny":{"speciesID":25,"caught":true}}"#
        let lost = try JSONDecoder().decode(ExpeditionLogKind.self, from: Data(old.utf8))
        let met = try JSONDecoder().decode(ExpeditionLogKind.self, from: Data(shiny.utf8))
        XCTAssertEqual(lost, .lost(speciesID: 25, percent: 12, loot: ExpeditionLoot()))
        XCTAssertEqual(met, .shiny(speciesID: 25, caught: true))
        let fused = ExpeditionLogKind.shiny(speciesID: 25, caught: true, body: 4)
        XCTAssertEqual(try JSONDecoder().decode(ExpeditionLogKind.self, from: JSONEncoder().encode(fused)), fused)
    }

    func testTheShinyEggComesBackInTheBagAsAShinyFusionEgg() throws {
        let id = DungeonID(fusionLab: "kanto")
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "d"
        st.claimedTodayTokensByProvider = ["test": 0]
        st.dungeons.catalog = .new
        st.inventory = [ItemKind.masterBall.rawValue: 3]
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("fusionlab-shiny-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        let s = CompanionStore(provider: AnyLineProvider(), clock: { self.now }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
        var found: (Expedition, DungeonEgg)?
        for seed in 1...80 as ClosedRange<UInt64> where found == nil {
            let e = walked(id, seed: seed, shiny: 1)
            if case .capture = e.phase, let egg = e.loot.eggs.first(where: { $0.id.hasPrefix("egg-") }) { found = (e, egg) }
        }
        let (e, egg) = try XCTUnwrap(found)
        s.changeDungeons { $0.expedition = e }
        XCTAssertEqual(s.throwAtBoss(.masterBall), true)
        let kept = try XCTUnwrap(s.dungeonProgress.eggs.first { $0.id == egg.id })
        XCTAssertEqual(kept.fusion, egg.fusion)
        XCTAssertEqual(kept.isShiny, true)
        XCTAssertEqual(kept.eggKind, kept.fusion.map { .fusion(.types(head: $0.head, body: $0.body)) })
        XCTAssertEqual(s.dungeonProgress.lastResult?.loot.eggs.first { $0.id == egg.id }, egg)
        XCTAssertEqual(s.state.fusionBossesCaught, 1, "only the boss's egg counts as a boss caught")
    }
}
