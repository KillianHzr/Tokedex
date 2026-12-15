import XCTest
@testable import Tokedex

/// The "Wild Pokémon" card of a Fusion Dungeon's page shows 16 fusions, not its species (F21, F22, F24).
final class FusionLabWildCardTests: XCTestCase {
    private func lab(_ region: String) -> FusionLab { FusionLab.all.first { $0.id == region }! }

    private let starters: [String: ClosedRange<Int>] = ["kanto": 1...9, "johto": 152...160, "hoenn": 252...260, "sinnoh": 387...395]

    func testTheCountIsEveryOrderedPairOfWilds() {
        let hoenn = lab("hoenn")
        XCTAssertEqual(hoenn.dungeon.wild.count, 65)
        XCTAssertEqual(hoenn.possibleFusions, 4_225)
        for region in FusionLab.all {
            let n = region.dungeon.wild.count
            XCTAssertEqual(region.possibleFusions, n * n, region.id)
        }
    }

    func testTheFirstFusionsAreSixteenDifferentStartersOfTheRegion() {
        for (region, range) in starters {
            let fusions = lab(region).firstFusions
            XCTAssertEqual(fusions.count, 16, region)
            XCTAssertEqual(Set(fusions).count, 16, region)
            for fusion in fusions {
                XCTAssertNotEqual(fusion.head, fusion.body, region)
                XCTAssertTrue(range.contains(fusion.head) && range.contains(fusion.body), "\(region) \(fusion)")
                XCTAssertNotNil(FusionCatalog.members.first { $0.id == fusion.head })
            }
        }
    }

    func testTheFirstFusionsNeverChange() {
        for region in FusionLab.all { XCTAssertEqual(region.firstFusions, region.firstFusions, region.id) }
        XCTAssertNotEqual(lab("kanto").firstFusions, lab("johto").firstFusions)
    }

    func testTheP2LaboratoryHasNoStarterAndShowsItsWilds() {
        let unova = lab("unova")
        let wild = Set(unova.dungeon.wild)
        XCTAssertTrue((495...503).allSatisfy { !FusionCatalog.memberIDs.contains($0) })
        let fusions = unova.firstFusions
        XCTAssertEqual(fusions.count, 16)
        XCTAssertEqual(Set(fusions).count, 16)
        for fusion in fusions {
            XCTAssertNotEqual(fusion.head, fusion.body)
            XCTAssertTrue(wild.contains(fusion.head) && wild.contains(fusion.body))
        }
        XCTAssertEqual(fusions, unova.firstFusions)
    }

    func testOtherFusionsDrawSixteenMoreFromAllTheWilds() {
        for region in FusionLab.all {
            let wild = Set(region.dungeon.wild)
            let first = region.otherFusions(seed: 1)
            XCTAssertEqual(first.count, 16, region.id)
            XCTAssertEqual(Set(first).count, 16, region.id)
            XCTAssertNotEqual(first, region.otherFusions(seed: 2), region.id)
            XCTAssertEqual(first, region.otherFusions(seed: 1), region.id)
            for fusion in first {
                XCTAssertTrue(wild.contains(fusion.head) && wild.contains(fusion.body))
            }
        }
        XCTAssertTrue((1...200 as ClosedRange<UInt64>).flatMap { lab("kanto").otherFusions(seed: $0) }.contains { $0.head == $0.body })
        let outsideStarters = (1...40 as ClosedRange<UInt64>).flatMap { lab("kanto").otherFusions(seed: $0) }
            .contains { !(1...9).contains($0.head) }
        XCTAssertTrue(outsideStarters)
    }

    func testTheButtonAndTheCountReadInEveryLanguage() {
        let expected: [AppLanguage: String] = [
            .ko: "다른 퓨전", .en: "Other fusions", .ja: "ほかのフュージョン", .es: "Otras fusiones", .fr: "Autres fusions",
            .pt: "Outras fusões", .de: "Andere Fusionen", .ru: "Другие слияния"]
        for language in AppLanguage.allCases {
            XCTAssertEqual(L(language).dungeonOtherFusions, expected[language], "\(language)")
            let count = L(language).fusionCount(4_225)
            XCTAssertEqual(count.filter(\.isNumber), "4225", "\(language)")
        }
        XCTAssertEqual(L(.fr).fusionCount(4_225), "4\u{202F}225")
        XCTAssertEqual(L(.en).fusionCount(4_225), "4,225")
    }
}
