import XCTest
@testable import Tokedex

final class PlaceWildsTests: XCTestCase {
    private func wild(_ id: String, bosses: [Int] = []) -> Set<Int> {
        Set(PlaceWilds.wild(placeID: id, tier: .t1, bosses: bosses))
    }

    func testViridianForestHasItsBugsPikachuAndPidgeyButNotNumelFromTheRadio() {
        let forest = wild("viridianForest")
        XCTAssertTrue([10, 13, 25, 16].allSatisfy(forest.contains))
        XCTAssertFalse(forest.contains(322))
    }

    func testPokemonTowerHasGastlyHaunterAndCubone() {
        XCTAssertTrue([92, 93, 104].allSatisfy(wild("pokemonTower").contains))
    }

    func testDragonsDenHasMagikarpDratiniAndDragonair() {
        XCTAssertTrue([129, 147, 148].allSatisfy(wild("dragonsDen").contains))
    }

    func testNoLegendaryOrMythicalAndOnlyBattleReadySpeciesInTheGeneratedTable() {
        let lines = PlaceWilds.table.split(separator: "\n")
        XCTAssertGreaterThan(lines.count, 50)
        for line in lines {
            let f = line.split(separator: "|")
            for id in f[1].split(separator: ",").compactMap({ Int($0) }) {
                XCTAssertNotEqual(SpeciesInfo.all[id]?.isLegendary, true, "\(f[0]) has legendary \(id)")
                XCTAssertNotNil(SpeciesBattleTable.all[id], "\(f[0]) has \(id), which the app cannot fight with")
            }
        }
    }

    func testPaldeanPlaceFallsBackOnTheThemeOfItsBosses() {
        let water = DungeonCatalog.themed([.water], tier: .t1)
        XCTAssertFalse(PlaceWilds.table.contains("casseroyaLake|"))
        XCTAssertEqual(PlaceWilds.wild(placeID: "casseroyaLake", tier: .t1, bosses: [977]), water)
    }
}
