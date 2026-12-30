import XCTest
@testable import Tokedex

/// A common line of three stages, or with `rare` a rare one, which takes several candies; and Ditto's.
private struct CandyProvider: PokeProviding {
    var rare = false
    private var rate: Int { rare ? 45 : 255 }
    func baseSpeciesIndex() async throws -> [BaseSpecies] { [BaseSpecies(id: rare ? 147 : 16, captureRate: rate)] }
    func baseSpecies(id: Int) async throws -> BaseSpecies? { BaseSpecies(id: id, captureRate: rate) }
    func line(baseSpeciesID id: Int) async throws -> EvoLine {
        if id == PokemonOdds.dittoSpeciesID {
            return EvoLine(baseID: id, tree: EvoNode(speciesID: id, children: []), rarity: .rare, names: [id: ["en": "Ditto"]])
        }
        if id == 147 {
            let last = EvoNode(speciesID: 149, children: [])
            return EvoLine(baseID: 147, tree: EvoNode(speciesID: 147, children: [EvoNode(speciesID: 148, children: [last])]),
                           rarity: .rare, names: [147: ["en": "D"], 148: ["en": "E"], 149: ["en": "F"]])
        }
        let last = EvoNode(speciesID: 18, children: [])
        return EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: [EvoNode(speciesID: 17, children: [last])]),
                       rarity: .common, names: [16: ["en": "A"], 17: ["en": "B"], 18: ["en": "C"]])
    }
}

private final class TestClock: @unchecked Sendable { var now = Date(timeIntervalSince1970: 1_798_545_600) }   // 2026-12-29

/// Candies used by themselves at each hatch, until none is left (Killian, 2026-12-29).
@MainActor
final class CandyChainTests: XCTestCase {
    private let clock = TestClock()

    private func file(_ edit: (inout CompanionState) -> Void) throws -> URL {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "2026-12-29"
        edit(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("candy-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return url
    }

    private func store(at url: URL, rare: Bool = false) -> CompanionStore {
        CompanionStore(provider: CandyProvider(rare: rare), clock: { [clock] in clock.now }, fileURL: url, rng: SeededRNG(seed: 7))
    }

    private func store(rare: Bool = false, _ edit: (inout CompanionState) -> Void) throws -> CompanionStore {
        store(at: try file(edit), rare: rare)
    }

    private func hatch(_ s: CompanionStore) async {
        clock.now += 60
        XCTAssertNil(s.state.active, "an egg")
        s.setEggUsageForTesting(s.eggHatchThreshold)
        await s.hatchIfNeeded()
    }

    private func tick(_ s: CompanionStore) {
        s.update(todayTokensByProvider: [:], todayDate: "2026-12-29", monthTotal: 0, burnTier: .idle,
                 limitWarning: false, hasUsageData: true)
    }

    /// The candies one Pokémon of the line needs from its hatch, by hand.
    private func needed(rare: Bool = false) async throws -> Int {
        let s = try store(rare: rare) { $0.inventory = ["rareCandy": 100] }
        await hatch(s)
        return s.maxRareCandyUseCount
    }

    func testEachHatchGraduatesUntilNoneIsLeft() async throws {
        let one = try await needed()
        XCTAssertGreaterThan(one, 0)
        let s = try store { $0.inventory = ["rareCandy": one * 2] }
        XCTAssertTrue(s.setCandyChain(.rareCandy, on: true))
        XCTAssertEqual(s.chainedCandies, [.rareCandy])

        await hatch(s)
        XCTAssertNil(s.state.active, "graduated as it hatched")
        XCTAssertEqual(s.state.dex.map(\.finalID), [18])
        XCTAssertEqual(s.itemCount(.rareCandy), one, "only what it needed")
        XCTAssertTrue(s.isCandyChained(.rareCandy))

        await hatch(s)
        XCTAssertEqual(s.state.dex.count, 2)
        XCTAssertEqual(s.itemCount(.rareCandy), 0)
        XCTAssertFalse(s.isCandyChained(.rareCandy), "none left: over")
    }

    func testSeveralCandiesAtOnceAndNothingLeftToPlayOnTheNextEgg() async throws {
        let one = try await needed(rare: true)
        XCTAssertGreaterThan(one, 1)
        let s = try store(rare: true) { $0.inventory = ["rareCandy": one + 5] }
        s.setCandyChain(.rareCandy, on: true)
        await hatch(s)
        XCTAssertEqual(s.state.dex.map(\.finalID), [149])
        XCTAssertEqual(s.itemCount(.rareCandy), 5)
        XCTAssertEqual(s.candyFeedbackAmount, 0)
        XCTAssertNil(s.celebration)
        XCTAssertNotNil(s.justGraduated, "the graduation is told")
    }

    /// Fewer than it needs: it gets them all the same, and the chain is over.
    func testTheLastOnesAreGivenEvenShort() async throws {
        let s = try store(rare: true) { $0.inventory = ["rareCandy": 2] }
        s.setCandyChain(.rareCandy, on: true)
        s.changeBag(.rareCandy, by: -1)
        XCTAssertTrue(s.isCandyChained(.rareCandy), "one left")
        await hatch(s)
        XCTAssertNotNil(s.state.active, "still raised")
        XCTAssertGreaterThan(s.state.active?.raising?.candiesUsed ?? 0, 0)
        XCTAssertEqual(s.itemCount(.rareCandy), 0)
        XCTAssertTrue(s.chainedCandies.isEmpty)
    }

    /// The Pokémon raised when it is turned on is left alone, whatever refreshes come.
    func testThePokemonRaisedNowIsLeftAlone() async throws {
        let s = try store { $0.inventory = ["rareCandy": 100] }
        await hatch(s)
        clock.now += 60
        s.setCandyChain(.rareCandy, on: true)
        tick(s)
        XCTAssertNotNil(s.state.active)
        XCTAssertEqual(s.itemCount(.rareCandy), 100)

        s.useRareCandy(count: .max)
        XCTAssertNil(s.state.active)
        await hatch(s)
        XCTAssertEqual(s.state.dex.count, 2, "the next one is fed")
    }

    func testStoppedItUsesNothing() async throws {
        let s = try store { $0.inventory = ["rareCandy": 100, "fusionCandy": 5] }
        s.setCandyChain(.rareCandy, on: true)
        s.setCandyChain(.fusionCandy, on: true)
        XCTAssertEqual(Set(s.chainedCandies), [.rareCandy, .fusionCandy])
        s.stopCandyChains()
        XCTAssertTrue(s.chainedCandies.isEmpty)
        await hatch(s)
        XCTAssertNotNil(s.state.active)
        XCTAssertEqual(s.itemCount(.rareCandy), 100)
    }

    /// Hatched while a team's dungeon paused the candies (its boss down, tokens grow the egg again): fed once it is back.
    func testOneHatchedDuringADungeonIsFedAfterIt() async throws {
        let team = [3, 6, 9, 25, 143, 130].map {   // six graduated open the forest, for Commons
            DexEntry(id: "t\($0)", baseID: $0, finalID: $0, chainOrder: [$0], rarity: .common, caughtAt: clock.now, nature: .hardy, profile: PokemonProfile.generate(seed: UInt64($0)))
        }
        let s = try store {
            $0.inventory = ["rareCandy": 100]
            $0.dex = team
        }
        s.setCandyChain(.rareCandy, on: true)
        XCTAssertTrue(s.startExpedition(.viridianForest, team: team.prefix(3).map(\.id)))
        await hatch(s)
        XCTAssertNotNil(s.state.active)
        XCTAssertEqual(s.itemCount(.rareCandy), 100, "paused")
        tick(s)
        XCTAssertEqual(s.itemCount(.rareCandy), 100, "still paused")
        s.abandonExpedition()
        tick(s)
        XCTAssertNil(s.state.active)
        XCTAssertLessThan(s.itemCount(.rareCandy), 100)
    }

    /// A disguised Ditto takes what reaches its reveal, then what Ditto needs.
    func testADisguisedDittoIsFedPastItsReveal() async throws {
        let s = try store {
            $0.inventory = ["rareCandy": 3000]
            $0.candyChains = ["rareCandy": self.clock.now]
            var mon = MonState(baseID: 16, pathIDs: [16], plannedPathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0,
                               rarity: .common, totalForms: 3, dittoDisguise: 16)
            mon.raising = RaisingRecord(hatchedAt: self.clock.now)
            $0.active = mon
        }
        for _ in 0..<300 where s.state.active != nil {
            tick(s)
            try? await Task.sleep(for: .milliseconds(5))
        }
        XCTAssertEqual(s.state.dex.map(\.finalID), [PokemonOdds.dittoSpeciesID])
    }

    /// A fusion takes Fusion Candies only, a Pokémon Rare Candies only.
    func testAFusionTakesItsOwnCandies() async throws {
        let s = try store {
            $0.inventory = ["rareCandy": 100, "fusionCandy": 100]
            $0.dex = (1...513).map { DexEntry(baseID: $0, finalID: $0, chainOrder: [$0], rarity: .common, caughtAt: self.clock.now) }
            $0.fusionsAnnounced = true
            $0.hatchMode = .fusion
            $0.eggIsFusion = true
        }
        s.setCandyChain(.rareCandy, on: true)
        await hatch(s)
        XCTAssertTrue(s.isRaisingFusion)
        XCTAssertEqual(s.itemCount(.rareCandy), 100)
        XCTAssertFalse(s.nextHatchTakes(.rareCandy), "said on hold: Home makes fusions")
        XCTAssertTrue(s.nextHatchTakes(.fusionCandy))
        s.setCandyChain(.rareCandy, on: false)
        s.useFusionCandy(count: .max)
        XCTAssertNil(s.state.active)

        let left = s.itemCount(.fusionCandy)
        s.setCandyChain(.fusionCandy, on: true)
        await hatch(s)
        XCTAssertEqual(s.state.graduatedFusions.count, 2)
        XCTAssertLessThan(s.itemCount(.fusionCandy), left)
        XCTAssertEqual(s.itemCount(.rareCandy), 100)
    }

    /// With both chains on, an egg of the Bag follows each graduation, and hatches fed.
    func testItWorksWithTheEggChain() async throws {
        let s = try store { $0.inventory = ["rareCandy": 100, "uncommonEgg": 2] }
        s.setCandyChain(.rareCandy, on: true)
        XCTAssertTrue(s.setEggChain(.item(.uncommonEgg)))
        await hatch(s)
        XCTAssertEqual(s.state.eggTier, .uncommon)
        XCTAssertEqual(s.itemCount(.uncommonEgg), 1)
    }

    func testItIsOfferedForSeveralCandiesOnlyAndKeptAcrossALaunch() throws {
        let url = try file { $0.inventory = ["rareCandy": 2, "fusionCandy": 1, "rareEgg": 4] }
        let s = store(at: url)
        XCTAssertFalse(s.setCandyChain(.fusionCandy, on: true), "one")
        XCTAssertFalse(s.setCandyChain(.rareEgg, on: true), "no candy")
        XCTAssertTrue(s.setCandyChain(.rareCandy, on: true))
        XCTAssertEqual(store(at: url).chainedCandies, [.rareCandy])

        // Sold to the merchant, the last one ends it.
        s.changeBag(.rareCandy, by: -2)
        XCTAssertTrue(s.chainedCandies.isEmpty)

        var st = CompanionState()
        st.inventory = ["rareCandy": 1, "rareEgg": 1]
        st.candyChains = ["rareCandy": clock.now, "fusionCandy": clock.now, "rareEgg": clock.now, "unknown": clock.now]
        XCTAssertEqual(Array(SaveTransfer.sanitized(st).candyChains.keys), ["rareCandy"])
    }

    // MARK: What they brought new (`CandyRecap`)

    private func entry(_ chain: [Int], at date: Date, _ edit: (inout DexEntry) -> Void = { _ in }) -> DexEntry {
        var e = DexEntry(baseID: chain[0], finalID: chain[chain.count - 1], chainOrder: chain, rarity: .common, caughtAt: date)
        edit(&e)
        return e
    }

    func testTheRecapTellsWhatIsNewOnly() async throws {
        let s = try store {
            $0.inventory = ["rareCandy": 100]
            $0.dex = [self.entry([16, 17], at: self.clock.now)]
        }
        clock.now += 60
        XCTAssertNil(s.state.candyRecap)
        s.setCandyChain(.rareCandy, on: true)
        XCTAssertTrue(s.candyRecapNews.isEmpty)
        await hatch(s)
        XCTAssertEqual(s.candyRecapNews.map(\.speciesID), [18], "16 and 17 were there")
        XCTAssertEqual(s.candyRecapNews.map(\.kind), [.species])
        await hatch(s)
        XCTAssertEqual(s.candyRecapNews.filter { !$0.isShiny }.count, 1, "a repeat adds nothing")
        XCTAssertFalse(s.candyRecapWaits, "still on")

        s.stopCandyChains()
        XCTAssertTrue(s.candyRecapWaits)
        s.markCandyRecapRead()
        XCTAssertNil(s.state.candyRecap)
    }

    func testEachNewsHasItsKind() throws {
        let start = clock.now, later = start + 60, after = start + 600
        let costume = try XCTUnwrap(CostumeCatalog.entries.first { $0.speciesID == 25 && $0.form == nil })
        let s = try store {
            $0.dex = [self.entry([37, 38], at: start - 60), self.entry([25, 26], at: start - 60), self.entry([25], at: later),
                      self.entry([16], at: later) { $0.releasedAt = later },
                      self.entry([37, 38], at: later) { $0.isShiny = true },
                      self.entry([37, 38], at: later) { $0.isShiny = true },
                      self.entry([37, 38], at: later) { $0.form = PokemonForm("alola") },
                      self.entry([25], at: later) { $0.costume = costume.code },
                      self.entry([133], at: later), self.entry([133], at: later), self.entry([1], at: after)]
            $0.fusionDex = [FusionDexEntry(key: FusionKey(head: 6, body: 3), isShiny: false, firstAt: start - 60),
                            FusionDexEntry(key: FusionKey(head: 3, body: 6), isShiny: true, firstAt: later)]
            $0.candyRecap = CandyRecap(since: start, until: start + 300, pikachuCostumes: [.belle])
        }
        let news = s.candyRecapNews
        func ids(_ kind: NewCatch.Kind) -> [Int] { news.filter { $0.kind == kind }.map(\.speciesID) }
        XCTAssertEqual(ids(.shiny), [37, 38])
        XCTAssertEqual(ids(.form), [37, 38])
        XCTAssertEqual(ids(.costume), [25, 25], "the Pokémon GO one and Pikachu's own")
        XCTAssertEqual(ids(.species), [133], "neither the one sent off nor what came after")
        XCTAssertEqual(ids(.fusion), [6])
        XCTAssertEqual(ids(.gigantamax), [25], "a Pikachu that stays one: the first with the factor")
        XCTAssertEqual(Set(news.map(\.id)).count, news.count)
        XCTAssertTrue(s.candyRecapWaits)
    }

    func testARecapWithNothingNewIsDropped() async throws {
        let s = try store {
            $0.inventory = ["rareCandy": 5]
            $0.dex = [self.entry([16, 17, 18], at: self.clock.now) { $0.isShiny = true }]
        }
        clock.now += 60
        s.setCandyChain(.rareCandy, on: true)
        await hatch(s)
        s.stopCandyChains()
        XCTAssertEqual(s.state.dex.count, 2)
        XCTAssertNil(s.state.candyRecap)
    }

    /// Turned on by 3.0.10, which kept no recap: it starts where the candies did.
    func testAChainFromBeforeTheRecapGetsOne() throws {
        let url = try file {
            $0.inventory = ["rareCandy": 5]
            $0.candyChains = ["rareCandy": self.clock.now]
        }
        XCTAssertEqual(store(at: url).state.candyRecap?.since, clock.now)
        var st = CompanionState()
        st.candyRecap = CandyRecap(since: clock.now)
        XCTAssertNil(SaveTransfer.sanitized(st).candyRecap, "no chain goes on with it")
        st.candyRecap?.until = clock.now
        XCTAssertNotNil(SaveTransfer.sanitized(st).candyRecap)
    }

    /// Chained again before it was read: the recap goes on, without what came between the two.
    func testAnUnreadRecapGoesOnWithoutWhatCameBetween() async throws {
        let s = try store { $0.inventory = ["rareCandy": 5] }
        s.setCandyChain(.rareCandy, on: true)
        await hatch(s)
        s.stopCandyChains()
        let first = s.candyRecapNews.count
        XCTAssertGreaterThan(first, 0)

        let start = clock.now
        var recap = try XCTUnwrap(s.state.candyRecap)
        clock.now += 600
        s.setCandyChain(.rareCandy, on: true)
        recap.resume(at: clock.now)
        XCTAssertEqual(s.state.candyRecap, recap)
        XCTAssertNil(recap.until)
        XCTAssertEqual(s.candyRecapNews.count, first, "still there")
        XCTAssertTrue(recap.covers(start))
        XCTAssertFalse(recap.covers(start + 300))
        XCTAssertTrue(recap.covers(start + 600))

        // What came in between is not told, and is known when it comes again.
        let told = try store {
            $0.dex = [self.entry([133], at: start + 300), self.entry([133], at: start + 700), self.entry([1], at: start + 700)]
            $0.candyRecap = recap
            $0.inventory = ["rareCandy": 5]
            $0.candyChains = ["rareCandy": start]
        }
        XCTAssertEqual(told.candyRecapNews.filter { $0.kind == .species }.map(\.speciesID), [1])
    }

    // MARK: Eggs put aside (`NextEgg`)

    func testEggsPutAsideHatchNextInOrder() async throws {
        let s = try store(rare: true) {
            $0.inventory = ["rareCandy": 100, "uncommonEgg": 2, "shinyStone": 1, "rareEgg": 3]
        }
        XCTAssertFalse(s.toggleNextEgg(.item(.shinyStone)), "their own button serves without the candies")
        s.setCandyChain(.rareCandy, on: true)
        XCTAssertTrue(s.setEggChain(.item(.rareEgg)))
        XCTAssertTrue(s.toggleNextEgg(.item(.shinyStone)))
        XCTAssertTrue(s.toggleNextEgg(.item(.uncommonEgg)))
        XCTAssertEqual(s.nextEggPlace(.item(.uncommonEgg)), 2)
        XCTAssertEqual(s.itemCount(.shinyStone), 1, "in the Bag until then")

        await hatch(s)
        XCTAssertEqual(s.state.eggTypeGuarantee, .dragon)
        XCTAssertEqual(s.itemCount(.shinyStone), 0)
        XCTAssertEqual(s.state.nextEggs, [.item(.uncommonEgg)])
        await hatch(s)
        XCTAssertEqual(s.state.eggTier, .uncommon)
        XCTAssertEqual(s.itemCount(.uncommonEgg), 1, "one of the two")
        XCTAssertTrue(s.state.nextEggs.isEmpty)
        XCTAssertEqual(s.itemCount(.rareEgg), 3, "the chain waited")
    }

    /// Every egg of the Bag can be put aside, and incubates as its own button makes it.
    func testEveryBagEggCanBePutAside() async throws {
        let splicedEgg = SplicedEgg(head: 6, body: 3)
        let wearerEgg = WearerEgg(id: "w", formKey: try XCTUnwrap(BattleForms.all.first { $0.speciesID == 384 }).key)
        let edit: (inout CompanionState) -> Void = {
            $0.inventory = ["rareCandy": 100, "legendaryEgg": 1, "typeNullEgg": 1, "fossilEgg": 1, "christmasEgg": 1, "birthdayEgg": 1,
                            "rareFusionEgg": 1]
            $0.dex = (1...513).map { self.entry([$0], at: self.clock.now) }
            $0.fusionsAnnounced = true
            $0.dungeons.eggs = [DungeonEgg(id: "d", baseID: 150, form: nil, isShiny: true, sourceSpeciesID: 150)]
            $0.splicedEggs = [splicedEgg]
            $0.costumeEggs = [CostumeEgg(month: 12, id: "c")]
            $0.wearerEggs = [wearerEgg]
        }
        let eggs: [NextEgg] = [.item(.legendaryEgg), .item(.typeNullEgg), .item(.fossilEgg), .item(.christmasEgg), .item(.birthdayEgg),
                               .item(.rareFusionEgg), .wearer(id: "w"),
                               .dungeon(id: "d"), .spliced(id: splicedEgg.id), .costume(month: 12)]
        for egg in eggs {
            let s = try store(edit)
            s.setCandyChain(.rareCandy, on: true)
            XCTAssertTrue(s.toggleNextEgg(egg), "\(egg)")
            XCTAssertEqual(s.nextHatchTakes(.rareCandy), true, "the egg under way is a Pokémon's")
            await hatch(s)
            XCTAssertNil(s.state.active)
            XCTAssertFalse(s.state.holds(egg), "\(egg) left the Bag")
            XCTAssertFalse(s.incubatesOrdinaryEgg, "\(egg)")
            XCTAssertEqual(s.state.eggIsFusion, egg.hatchesFusion, "\(egg)")
            switch egg {
            case .dungeon: XCTAssertEqual(s.state.eggFromDungeon?.isShiny, true)
            case .wearer: XCTAssertEqual(s.state.eggFromWearer, wearerEgg)
            case .spliced: XCTAssertEqual(s.state.eggSpliced, splicedEgg)
            case .item, .costume: break
            }
            XCTAssertTrue(s.state.nextEggs.isEmpty)
        }
    }

    func testEggsPutAsideAreKeptAcrossALaunch() throws {
        let url = try file { $0.inventory = ["rareCandy": 100, "uncommonEgg": 1, "shinyStone": 1] }
        let s = store(at: url)
        s.setCandyChain(.rareCandy, on: true)
        s.toggleNextEgg(.item(.shinyStone))
        s.toggleNextEgg(.item(.uncommonEgg))
        XCTAssertEqual(store(at: url).state.nextEggs, [.item(.shinyStone), .item(.uncommonEgg)])

        var st = s.state
        st.inventory["shinyStone"] = nil
        st.nextEggs.append(.dungeon(id: "gone"))
        XCTAssertEqual(SaveTransfer.sanitized(st).nextEggs, [.item(.uncommonEgg)])
    }

    /// One on hold (the graduation gives the same egg for free) lets the others through, and does not count in the line.
    func testAnEggOnHoldLetsTheOthersThrough() async throws {
        let s = try store {
            $0.inventory = ["rareCandy": 100, "pokemonEgg": 1, "uncommonEgg": 1]
            $0.dex = (1...513).map { self.entry([$0], at: self.clock.now) }
            $0.fusionsAnnounced = true
            $0.hatchMode = .fusion
        }
        s.setCandyChain(.rareCandy, on: true)
        XCTAssertTrue(s.toggleNextEgg(.item(.pokemonEgg)), "Home makes fusions: this one is worth it")
        XCTAssertTrue(s.toggleNextEgg(.item(.uncommonEgg)))
        XCTAssertEqual(s.nextEggPlace(.item(.uncommonEgg)), 2)
        s.setHatchMode(.pokemon)
        XCTAssertNil(s.nextEggPlace(.item(.pokemonEgg)))
        XCTAssertEqual(s.nextEggPlace(.item(.uncommonEgg)), 1)
        await hatch(s)
        XCTAssertEqual(s.state.eggTier, .uncommon)
        XCTAssertEqual(s.state.nextEggs, [.item(.pokemonEgg)])
        XCTAssertEqual(s.itemCount(.pokemonEgg), 1)
    }

    func testAnEggPutAsideCanBeTakenBackOrSold() async throws {
        let s = try store { $0.inventory = ["rareCandy": 100, "uncommonEgg": 1, "pokemonEgg": 2] }
        s.setCandyChain(.rareCandy, on: true)
        XCTAssertFalse(s.toggleNextEgg(.item(.pokemonEgg)), "a graduation gives the same for free")
        s.toggleNextEgg(.item(.uncommonEgg))
        s.toggleNextEgg(.item(.uncommonEgg))
        await hatch(s)
        XCTAssertTrue(s.incubatesOrdinaryEgg)
        XCTAssertEqual(s.itemCount(.uncommonEgg), 1)
        s.toggleNextEgg(.item(.uncommonEgg))
        s.changeBag(.uncommonEgg, by: -1)
        XCTAssertTrue(s.state.nextEggs.isEmpty)
    }
}
