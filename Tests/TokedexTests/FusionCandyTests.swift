import XCTest
@testable import Tokedex

/// Charmander's line evolves (three forms); every other species is a line of one.
private struct FusionCandyProvider: PokeProviding {
    func line(baseSpeciesID: Int) async throws -> EvoLine {
        if baseSpeciesID == 4 {
            let tree = EvoNode(speciesID: 4, children: [EvoNode(speciesID: 5, children: [EvoNode(speciesID: 6, children: [])])])
            return EvoLine(baseID: 4, tree: tree, rarity: .rare,
                           names: [4: ["en": "Charmander"], 5: ["en": "Charmeleon"], 6: ["en": "Charizard"]])
        }
        return EvoLine(baseID: baseSpeciesID, tree: EvoNode(speciesID: baseSpeciesID, children: []), rarity: .common,
                       names: [:])
    }
    func baseSpeciesIndex() async throws -> [BaseSpecies] { [BaseSpecies(id: 1, captureRate: 45)] }
    func baseSpecies(id: Int) async throws -> BaseSpecies? { BaseSpecies(id: id, captureRate: 45) }
}

/// A Fusion Candy works as a Rare Candy does: several at once, only the ones the fusion needs, and the EXP thrown
/// away at its graduation leaves crumbs, a hundred of which make a Fusion Candy.
@MainActor
final class FusionCandyTests: XCTestCase {
    private let date = Date(timeIntervalSince1970: 1_796_800_000)

    /// A store raising a fusion hatched from `raised` (4 is Charmander's three forms, any other a single form).
    private func store(raised: Int, candies: Int, crumbs: Int = 0, rareCandies: Int = 0,
                       edit: (inout CompanionState) -> Void = { _ in }) async throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "2026-12-14"
        st.dex = (1...513).map { DexEntry(baseID: $0, finalID: $0, chainOrder: [$0], rarity: .common, caughtAt: date) }
        st.hatchMode = .fusion
        st.eggIsFusion = true
        st.pendingHatchID = raised
        st.pendingFusionPartner = FusionPartner(speciesID: 2, form: nil, isHead: false)
        st.inventory = [ItemKind.fusionCandy.rawValue: candies, ItemKind.rareCandy.rawValue: rareCandies]
        st.fusionCandyCrumbs = crumbs
        edit(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("fusion-candy-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        let s = CompanionStore(provider: FusionCandyProvider(), clock: { self.date }, fileURL: url, rng: SeededRNG(seed: 7))
        s.setEggUsageForTesting(s.eggHatchThreshold)
        await s.hatchIfNeeded()
        XCTAssertTrue(s.isRaisingFusion)
        return s
    }

    /// Grows the fusion raised, a single form, until `remaining` EXP is left to graduate.
    private func grow(_ s: CompanionStore, leaving remaining: Int) {
        s.applyUsage(s.growthToGraduation - remaining, isTokenUsage: false)
        XCTAssertEqual(s.growthToGraduation, remaining)
    }

    /// Only the candies the fusion needs are spent, however many are asked for or held.
    func testABatchSpendsOnlyTheCandiesTheFusionNeeds() async throws {
        let s = try await store(raised: 4, candies: 50)
        let need = s.growthToGraduation
        let needed = (need + FusionCandy.xp - 1) / FusionCandy.xp
        XCTAssertGreaterThan(needed, 1, "a three-form fusion takes several")
        XCTAssertLessThan(needed, 50)
        XCTAssertEqual(s.maxFusionCandyUseCount, needed)
        XCTAssertTrue(s.canUseFusionCandy)
        let plan = try XCTUnwrap(s.planFusionCandyUse(count: 99))
        XCTAssertEqual(plan.count, needed, "capped at what is needed")
        XCTAssertTrue(plan.graduates)
        XCTAssertEqual(plan.xp, needed * FusionCandy.xp)
        XCTAssertEqual(plan.discardedXP, needed * FusionCandy.xp - need)
        XCTAssertEqual(s.useFusionCandy(count: 99), .graduated)
        XCTAssertEqual(s.itemCount(.fusionCandy), 50 - needed)
        XCTAssertNil(s.state.active, "graduated")
        XCTAssertEqual(s.maxFusionCandyUseCount, 0)
    }

    /// A short batch evolves the fusion and carries the rest over, nothing thrown away.
    func testAShortBatchEvolvesAndCarriesTheRestOver() async throws {
        let s = try await store(raised: 4, candies: 50)
        let stageCost = s.stageThreshold(for: try XCTUnwrap(s.state.active))
        let count = stageCost / FusionCandy.xp + 1
        let plan = try XCTUnwrap(s.planFusionCandyUse(count: count))
        XCTAssertTrue(plan.evolves)
        XCTAssertFalse(plan.graduates)
        XCTAssertEqual(plan.discardedXP, 0)
        XCTAssertEqual(plan.carryoverXP, count * FusionCandy.xp - stageCost)
        XCTAssertEqual(s.useFusionCandy(count: count), .evolved)
        XCTAssertEqual(s.itemCount(.fusionCandy), 50 - count)
        XCTAssertEqual(s.state.active?.stageIndex, 1)
        XCTAssertEqual(s.state.active?.usedAtStage, plan.carryoverXP)
        XCTAssertEqual(s.state.fusionCandyCrumbs, 0)
        XCTAssertEqual(s.candyFeedbackAmount, count * FusionCandy.xp, "the +XP is shown as a Rare Candy's")
    }

    /// Nothing to use without a fusion raised, without a candy, or while the team explores.
    func testNothingToUseWithoutAFusionOrACandy() async throws {
        let none = try await store(raised: 20, candies: 0)
        XCTAssertEqual(none.maxFusionCandyUseCount, 0)
        XCTAssertNil(none.planFusionCandyUse(count: 1))
        XCTAssertEqual(none.useFusionCandy(), .unavailable)
        // A Pokémon raised, not a fusion: no Fusion Candy.
        var st = CompanionState()
        st.installBaselineSet = true
        st.inventory = [ItemKind.fusionCandy.rawValue: 3]
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("fusion-candy-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        let plain = CompanionStore(provider: FusionCandyProvider(), clock: { self.date }, fileURL: url, rng: SeededRNG(seed: 7))
        await plain.hatch(baseID: 20)
        XCTAssertFalse(plain.isRaisingFusion)
        XCTAssertEqual(plain.maxFusionCandyUseCount, 0)
        XCTAssertEqual(plain.useFusionCandy(), .unavailable)
        XCTAssertEqual(plain.itemCount(.fusionCandy), 3)
        // Rare Candies still do nothing for a fusion.
        let fusion = try await store(raised: 20, candies: 2, rareCandies: 3)
        XCTAssertEqual(fusion.maxRareCandyUseCount, 0)
    }

    /// A candy gives 25M: with 41M left to graduate, two candies throw 9M away, three crumbs (2.5M each).
    func testEXPThrownAwayAtGraduationLeavesCrumbs() async throws {
        XCTAssertEqual(FusionCandy.crumbXP, FusionCandy.xp / 10)
        XCTAssertEqual(FusionCandy.crumbsPerCandy, 100)
        let s = try await store(raised: 20, candies: 3)
        grow(s, leaving: 41_000_000)
        let plan = try XCTUnwrap(s.planFusionCandyUse(count: 3))
        XCTAssertEqual(plan.count, 2)
        XCTAssertEqual(plan.discardedXP, 9_000_000)
        XCTAssertEqual(plan.crumbs, 3)
        XCTAssertEqual(s.useFusionCandy(count: 3), .graduated)
        XCTAssertEqual(s.state.fusionCandyCrumbs, 3)
        XCTAssertEqual(s.state.candyCrumbs, 0, "the Rare Candy's crumbs are another count")
        XCTAssertEqual(s.candyFeedbackCrumbs, 3)
        XCTAssertEqual(s.candyFeedbackCrumbCandies, 0)
        XCTAssertEqual(s.candyFeedbackCrumbItem, .fusionCandy)
        XCTAssertEqual(s.itemCount(.fusionCandy), 1)
    }

    /// The hundredth crumb makes a Fusion Candy at once; what is past it stays.
    func testAHundredCrumbsMakeAFusionCandy() async throws {
        let s = try await store(raised: 20, candies: 1, crumbs: 99)
        grow(s, leaving: 16_000_000)
        XCTAssertEqual(s.useFusionCandy(), .graduated)
        XCTAssertEqual(s.state.fusionCandyCrumbs, 2, "99 + 3 = 102")
        XCTAssertEqual(s.itemCount(.fusionCandy), 1, "one used, one made")
        XCTAssertEqual(s.itemCount(.rareCandy), 0)
        XCTAssertEqual(s.candyFeedbackCrumbCandies, 1)
    }

    /// The Bag keeps the Fusion Candy's card, at 0, while crumbs wait for the next candy.
    func testTheBagKeepsTheFusionCandyCardWhileCrumbsWait() async throws {
        let s = try await store(raised: 20, candies: 1)
        grow(s, leaving: 16_000_000)
        XCTAssertEqual(s.useFusionCandy(), .graduated)
        XCTAssertEqual(s.itemCount(.fusionCandy), 0)
        XCTAssertFalse(s.ownedItems.contains { $0.kind == .fusionCandy })
        XCTAssertEqual(s.bagItems.first { $0.kind == .fusionCandy }?.count, 0)
        let noCrumb = try await store(raised: 20, candies: 0)
        XCTAssertFalse(noCrumb.bagItems.contains { $0.kind == .fusionCandy }, "no crumb, no card")
        // A Rare Candy's crumbs keep the Rare Candy's card, not this one.
        let rare = try await store(raised: 20, candies: 0) { $0.candyCrumbs = 5 }
        XCTAssertEqual(rare.bagItems.first?.kind, .rareCandy)
        XCTAssertFalse(rare.bagItems.contains { $0.kind == .fusionCandy })
    }

    func testASaveWithoutFusionCrumbsReadsZeroAndKeepsThem() throws {
        let json = #"{"installBaselineSet":true,"usedSinceInstall":5,"lastDate":"d","dex":[],"language":"ko"}"#
        XCTAssertEqual(try JSONDecoder().decode(CompanionState.self, from: Data(json.utf8)).fusionCandyCrumbs, 0)
        var st = CompanionState()
        st.fusionCandyCrumbs = 37
        XCTAssertEqual(try JSONDecoder().decode(CompanionState.self, from: JSONEncoder().encode(st)).fusionCandyCrumbs, 37)
    }

    /// An imported save's count is added to: a negative or huge one is brought back in range.
    func testAnImportedSavesFusionCrumbsAreClamped() {
        var st = CompanionState()
        st.fusionCandyCrumbs = -5
        XCTAssertEqual(SaveTransfer.sanitized(st).fusionCandyCrumbs, 0)
        st.fusionCandyCrumbs = .max
        XCTAssertEqual(SaveTransfer.sanitized(st).fusionCandyCrumbs, SaveTransfer.maxItemCount)
    }

    /// The fusion items have a Bag tab and a Shop tab of their own, beside the raising one.
    func testFusionItemsHaveTheirOwnBagAndShopTabs() async throws {
        let fusionItems = ItemKind.allCases.filter(\.isFusionItem)
        XCTAssertTrue(fusionItems.contains(.fusionCandy) && fusionItems.contains(.fusionEgg))
        for kind in fusionItems {
            XCTAssertEqual(CompanionStore.bagSection(of: kind), .fusions, "\(kind)")
            XCTAssertEqual(BagView.Section.of(kind), .fusions, "\(kind)")
        }
        XCTAssertEqual(CompanionStore.ShopSection.fusions.tab, .fusions)
        XCTAssertEqual(CompanionStore.ShopTab.fusions.sections, [.fusions])
        XCTAssertEqual(BagView.Section.of(.rareCandy), .raising)
        XCTAssertEqual(BagView.Section.of(.pokemonEgg), .raising)
        // The Shop lists them in their tab once fusions are open, none in the others.
        let s = try await store(raised: 20, candies: 0)
        let tabs = s.shopTabs
        let fusions = try XCTUnwrap(tabs.first { $0.tab == .fusions })
        let sold = fusions.sections.flatMap(\.entries)
        XCTAssertEqual(Set(sold), Set([ItemKind.uncommonFusionEgg, .rareFusionEgg, .superSplicers, .dnaReverser, .fusionCandy]
            .map { ShopEntry.item($0) }))
        for tab in tabs where tab.tab != .fusions {
            XCTAssertFalse(tab.sections.flatMap(\.entries).contains { entry in
                if case .item(let kind) = entry { return kind.isFusionItem }
                return false
            }, "\(tab.tab)")
        }
        // In the Bag they sort together, the fusion eggs first, in the items' own order.
        XCTAssertTrue(CompanionStore.bagOrdered(.fusionEgg, .fusionCandy))
        XCTAssertTrue(CompanionStore.bagOrdered(.rareCandy, .fusionEgg), "the raising tab comes first")
    }
}
