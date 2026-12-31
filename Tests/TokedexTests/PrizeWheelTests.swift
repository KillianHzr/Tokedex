import XCTest
@testable import Tokedex

private struct WheelProvider: PokeProviding {
    func baseSpeciesIndex() async throws -> [BaseSpecies] { [BaseSpecies(id: 16, captureRate: 255)] }
    func baseSpecies(id: Int) async throws -> BaseSpecies? { BaseSpecies(id: id, captureRate: 255) }
    func line(baseSpeciesID id: Int) async throws -> EvoLine {
        EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []), rarity: .common, names: [:])
    }
}

/// The Shop's wheel (issue #284).
@MainActor
final class PrizeWheelTests: XCTestCase {
    private func store(tokens: Int) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.usedSinceInstall = tokens
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("wheel-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return CompanionStore(provider: WheelProvider(), clock: { Date(timeIntervalSince1970: 1_798_632_000) }, fileURL: url,
                              rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    func testASpinIsPaidAndItsPrizeIsInTheBagAtOnce() throws {
        let s = try store(tokens: 2_500_000_000)
        var won: [ItemKind] = []
        while let prize = s.spinWheel() { won.append(prize) }
        XCTAssertEqual(won.count, 2, "as often as the wallet allows")
        XCTAssertEqual(s.availableTokens, 500_000_000)
        XCTAssertFalse(s.canSpinWheel)
        for kind in [ItemKind.legendaryEgg, .mint] { XCTAssertEqual(s.itemCount(kind), won.count { $0 == kind }, kind.rawValue) }
        let journal = s.luckJournal.filter { $0.kind == .prizeWheel }
        XCTAssertEqual(journal.reduce(0) { $0 + $1.trials }, 2)
        XCTAssertEqual(journal.reduce(0) { $0 + $1.hits }, won.count { $0 == .legendaryEgg })
    }

    /// Its eggs, kept or used, hide none of those the achievements gave (`EggStock`).
    func testItsEggsDoNotCountAsAnAchievements() throws {
        let s = try store(tokens: 40_000_000_000)
        while s.spinWheel() != nil {}
        XCTAssertGreaterThan(s.itemCount(.legendaryEgg), 0)
        XCTAssertEqual(EggStock.used(in: s.state)[.legendary], 0)
        var st = s.state
        st.claimedAchievements.formUnion(["legendaryEgg@1", "legendaryEgg@2"])
        XCTAssertEqual(EggStock.used(in: st)[.legendary], 2)
    }

    func testOneSpinInFourIsALegendaryEgg() throws {
        XCTAssertEqual((0..<100).count { PrizeWheel.prize(roll: UInt64($0)) == .legendaryEgg }, 25)
        XCTAssertEqual(Double(PrizeWheel.wedges.count { $0 == .legendaryEgg }) / Double(PrizeWheel.wedges.count), 0.25, "as drawn")
        let s = try store(tokens: 4_000_000_000_000)
        let eggs = (0..<4_000).count { _ in s.spinWheel() == .legendaryEgg }
        XCTAssertGreaterThan(eggs, 880)
        XCTAssertLessThan(eggs, 1_120)
    }

    /// Where it stops is what was won, spin after spin, and it never turns back.
    func testItStopsOnTheWedgeOfThePrize() {
        var angle = 0.0
        for wedge in Array(PrizeWheel.wedges.indices) + [0, 0, 7, 3] {
            for offset in [-0.36, 0, 0.36] {
                let end = PrizeWheel.angle(from: angle, to: wedge, turns: 5, offset: offset)
                XCTAssertGreaterThan(end, angle + 5 * 360 - 0.001)
                XCTAssertLessThan(end, angle + 6 * 360 + 0.001)
                XCTAssertEqual(PrizeWheel.wedge(at: end), wedge, "\(wedge) \(offset)")
                angle = end
            }
        }
    }
}
