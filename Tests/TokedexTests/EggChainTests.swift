import XCTest
@testable import Tokedex

/// Two single-stage lines, one common and one rare, so a graduation is one step and a guarantee shows.
private struct ChainProvider: PokeProviding {
    static let rates = [1: 255, 3: 30]
    func baseSpeciesIndex() async throws -> [BaseSpecies] { Self.rates.map { BaseSpecies(id: $0.key, captureRate: $0.value) } }
    func baseSpecies(id: Int) async throws -> BaseSpecies? { Self.rates[id].map { BaseSpecies(id: id, captureRate: $0) } }
    func line(baseSpeciesID id: Int) async throws -> EvoLine {
        EvoLine(baseID: id, tree: EvoNode(speciesID: id, children: []),
                rarity: Rarity.from(captureRate: Self.rates[id] ?? 255, isLegendary: false, isMythical: false),
                names: [id: ["en": "M\(id)"]])
    }
}

/// The Bag's eggs used one after another, at each graduation, until none is left (Killian, 2026-12-26).
@MainActor
final class EggChainTests: XCTestCase {
    private let date = Date(timeIntervalSince1970: 1_798_286_400)   // 2026-12-26 12:00 UTC

    private func graduated(_ ids: some Sequence<Int>) -> [DexEntry] {
        ids.map { DexEntry(baseID: $0, finalID: $0, chainOrder: [$0], rarity: .common, caughtAt: date) }
    }

    private func file(_ edit: (inout CompanionState) -> Void) throws -> URL {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "2026-12-26"
        st.active = MonState(baseID: 1, pathIDs: [1], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 1)
        edit(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("chain-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return url
    }

    private func store(at url: URL) -> CompanionStore {
        CompanionStore(provider: ChainProvider(), clock: { self.date }, fileURL: url, rng: SeededRNG(seed: 7))
    }

    private func store(_ edit: (inout CompanionState) -> Void) throws -> CompanionStore { store(at: try file(edit)) }

    /// Raises the Pokémon to its graduation; the next egg is incubating.
    private func graduate(_ s: CompanionStore) async {
        // A usage update loads the line, as the app's first refresh does.
        s.update(todayTokensByProvider: [:], todayDate: "2026-12-26", monthTotal: 0, burnTier: .idle,
                 limitWarning: false, hasUsageData: true)
        for _ in 0..<300 where s.currentLine == nil { try? await Task.sleep(for: .milliseconds(5)) }
        s.applyUsage(1_000_000_000_000)
        XCTAssertNil(s.state.active, "graduated")
    }

    private func hatch(_ s: CompanionStore) async {
        s.setEggUsageForTesting(s.eggHatchThreshold)
        await s.hatchIfNeeded()
        XCTAssertNotNil(s.state.active, "hatched")
    }

    func testEachGraduationUsesOneUntilNoneIsLeft() async throws {
        let s = try store { $0.inventory = ["rareEgg": 2] }
        XCTAssertTrue(s.setEggChain(.item(.rareEgg)))
        XCTAssertNotNil(s.state.active, "the Pokémon raised is not sent off")
        XCTAssertEqual(s.itemCount(.rareEgg), 2)

        await graduate(s)
        XCTAssertEqual(s.justGraduated, "M1", "the graduation is still told")
        XCTAssertEqual(s.state.eggTier, .rare)
        XCTAssertEqual(s.itemCount(.rareEgg), 1)
        XCTAssertEqual(s.state.eggChain, .item(.rareEgg))
        XCTAssertFalse(s.state.dex.contains(where: \.isReleased))

        await hatch(s)
        XCTAssertEqual(s.state.active?.baseID, 3, "the Rare Egg's guarantee")
        await graduate(s)
        XCTAssertEqual(s.itemCount(.rareEgg), 0)
        XCTAssertEqual(s.state.eggTier, .rare, "the last one incubates")
        XCTAssertNil(s.state.eggChain, "none left: over")

        await hatch(s)
        await graduate(s)
        XCTAssertTrue(s.incubatesOrdinaryEgg, "the free egg again")
        XCTAssertEqual(s.itemCount(.rareEgg), 0)
    }

    func testStoppedOrNeverStartedItUsesNothing() async throws {
        let s = try store { $0.inventory = ["rareEgg": 3] }
        XCTAssertTrue(s.setEggChain(.item(.rareEgg)))
        XCTAssertTrue(s.setEggChain(nil))
        await graduate(s)
        XCTAssertTrue(s.incubatesOrdinaryEgg)
        XCTAssertEqual(s.itemCount(.rareEgg), 3)
    }

    /// The last egg used by hand ends it too: those bought later wait.
    func testTheLastEggUsedByHandEndsIt() throws {
        let s = try store {
            $0.inventory = ["rareEgg": 1]
            $0.eggChain = .item(.rareEgg)
        }
        XCTAssertEqual(s.state.eggChain, .item(.rareEgg), "one left is still to come")
        XCTAssertTrue(s.useBagEgg(.rareEgg))
        XCTAssertNil(s.state.eggChain)
    }

    /// Sold to the merchant or taken by the villains (`changeBag`), the last one ends it: an egg bought later is kept.
    func testEggsGoneFromTheBagEndIt() async throws {
        let s = try store { $0.inventory = ["rareEgg": 3] }
        XCTAssertTrue(s.setEggChain(.item(.rareEgg)))
        s.changeBag(.rareEgg, by: -1)
        XCTAssertEqual(s.state.eggChain, .item(.rareEgg), "two left")
        s.changeBag(.rareEgg, by: -2)
        XCTAssertNil(s.state.eggChain)
        s.changeBag(.rareEgg, by: 1)
        await graduate(s)
        XCTAssertEqual(s.itemCount(.rareEgg), 1, "bought to keep")
    }

    func testItIsOfferedForSeveralEggsOnly() throws {
        let s = try store { $0.inventory = ["rareEgg": 1, "uncommonEgg": 2, "fireStone": 5, "pokemonEgg": 4, "fusionEgg": 3] }
        XCTAssertFalse(s.canChainEggs(.item(.rareEgg)), "one")
        XCTAssertFalse(s.setEggChain(.item(.rareEgg)))
        XCTAssertTrue(s.canChainEggs(.item(.uncommonEgg)))
        XCTAssertFalse(s.canChainEggs(.item(.fireStone)), "a stone is no egg")
        XCTAssertFalse(s.canChainEggs(.item(.pokemonEgg)), "a graduation gives the same for free")
        XCTAssertFalse(s.canChainEggs(.item(.fusionEgg)), "fusions are not open")
    }

    /// A plain egg is spent only where it changes something: never in place of the same egg, free.
    func testAPlainEggIsNotSpentForTheFreeOne() async throws {
        let s = try store {
            $0.dex = self.graduated(1...513)
            $0.inventory = ["pokemonEgg": 2, "fusionEgg": 2]
        }
        XCTAssertTrue(s.setEggChain(.item(.fusionEgg)))
        s.setHatchMode(.fusion)
        XCTAssertFalse(s.canChainEggs(.item(.fusionEgg)))
        XCTAssertFalse(s.hasChainEgg(.item(.fusionEgg)), "said on hold")
        XCTAssertTrue(s.canChainEggs(.item(.pokemonEgg)))
        await graduate(s)
        XCTAssertTrue(s.state.eggIsFusion, "the free egg is a fusion's already")
        XCTAssertEqual(s.itemCount(.fusionEgg), 2, "none spent")
    }

    /// Every counted egg keeps what makes it that egg when the chain takes it, as when its button does.
    func testTheChainIncubatesTheSameEggAsItsButton() async throws {
        let kinds = ItemKind.allCases.filter { $0.chainsAsEgg && $0 != .pokemonEgg }
        XCTAssertTrue(kinds.contains(.fossilEgg) && kinds.contains(.christmasEgg) && kinds.contains(.legendaryFusionEgg))
        for kind in kinds {
            let edit: (inout CompanionState) -> Void = {
                $0.dex = self.graduated(1...513)
                $0.inventory = [kind.rawValue: 2]
            }
            let byHand = try store(edit), chained = try store(edit)
            let used = switch kind {
            case .legendaryEgg: byHand.useLegendaryEgg()
            case .birthdayEgg: byHand.useBirthdayEgg()
            case .typeNullEgg: byHand.useTypeNullEgg()
            case .fossilEgg: byHand.useFossilEgg()
            case _ where kind.isFusionEgg: byHand.useFusionEgg(kind)
            case _ where kind.isShopEgg: byHand.useBagEgg(kind)
            default: EventEgg(item: kind).map { byHand.useEventEgg($0) } ?? false
            }
            XCTAssertTrue(used, "\(kind)")
            XCTAssertTrue(chained.setEggChain(.item(kind)), "\(kind)")
            await graduate(chained)
            XCTAssertEqual(chained.itemCount(kind), 1, "\(kind)")
            func egg(_ s: CompanionStore) -> [String] {
                let st = s.state
                return ["\(st.eggTier as Any)", "\(st.eggTypeGuarantee as Any)", "\(st.eggEvent as Any)", "\(st.eggIsFusion)",
                        "\(st.eggFromLegendaryEgg)", "\(st.eggFromBirthdayEgg)", "\(st.eggFromFossilEgg)", "\(st.eggFromTypeNullEgg)",
                        "\(st.eggEventKey as Any)", kind == .typeNullEgg ? "\(st.pendingHatchID as Any)" : ""]
            }
            XCTAssertEqual(egg(chained), egg(byHand), "\(kind)")
            if kind != .fusionEgg { XCTAssertTrue(!chained.incubatesOrdinaryEgg, "\(kind)") }
        }
    }

    func testCostumeEggsChainByMonth() async throws {
        let s = try store {
            $0.dex = [DexEntry(baseID: 172, finalID: 26, chainOrder: [172, 25, 26], rarity: .common, caughtAt: self.date)]
            $0.costumeEggs = [CostumeEgg(month: 11, id: "n"), CostumeEgg(month: 12, id: "a"), CostumeEgg(month: 12, id: "b")]
        }
        XCTAssertFalse(s.canChainEggs(.costume(month: 11)), "one")
        XCTAssertTrue(s.setEggChain(.costume(month: 12)))
        await graduate(s)
        XCTAssertEqual(s.state.eggFromCostume?.id, "a")
        XCTAssertEqual(s.state.costumeEggs.map(\.id), ["n", "b"])
        XCTAssertEqual(s.state.eggChain, .costume(month: 12))
    }

    /// Costume Eggs with no costume left to give stay in the Bag, and the free egg comes.
    func testLockedCostumeEggsAreKept() async throws {
        let s = try store {
            $0.costumeEggs = [CostumeEgg(month: 12, id: "a"), CostumeEgg(month: 12, id: "b")]
            $0.eggChain = .costume(month: 12)
        }
        XCTAssertFalse(s.canChainEggs(.costume(month: 12)))
        await graduate(s)
        XCTAssertTrue(s.incubatesOrdinaryEgg)
        XCTAssertEqual(s.state.costumeEggs.count, 2)
    }

    /// A fusion's graduation is another path: it takes the chain's egg too.
    func testAFusionsGraduationTakesTheNextEgg() async throws {
        let s = try store {
            $0.dex = self.graduated(1...513)
            $0.inventory = ["rareEgg": 2]
            $0.active?.fusion = FusionPartner(speciesID: 4, form: nil, isHead: false)
        }
        XCTAssertTrue(s.setEggChain(.item(.rareEgg)))
        await graduate(s)
        XCTAssertEqual(s.state.graduatedFusions.count, 1)
        XCTAssertEqual(s.state.eggTier, .rare)
        XCTAssertFalse(s.state.eggIsFusion)
        XCTAssertEqual(s.itemCount(.rareEgg), 1)
    }

    func testItIsKeptAcrossALaunchAndDroppedWithoutEggs() throws {
        let url = try file { $0.inventory = ["rareEgg": 2] }
        XCTAssertTrue(store(at: url).setEggChain(.item(.rareEgg)))
        XCTAssertEqual(store(at: url).state.eggChain, .item(.rareEgg))

        var st = CompanionState()
        st.eggChain = .item(.rareEgg)
        XCTAssertNil(SaveTransfer.sanitized(st).eggChain, "none in the Bag")
        st.inventory = ["rareEgg": 1, "fireStone": 2]
        XCTAssertEqual(SaveTransfer.sanitized(st).eggChain, .item(.rareEgg))
        st.eggChain = .item(.fireStone)
        XCTAssertNil(SaveTransfer.sanitized(st).eggChain)
        st.eggChain = .costume(month: 3)
        XCTAssertNil(SaveTransfer.sanitized(st).eggChain)
    }
}
