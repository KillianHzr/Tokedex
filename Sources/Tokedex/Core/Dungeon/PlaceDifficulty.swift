import Foundation

/// Q67: the new places' foes are tuned one by one by `ZZPlaceBalanceSim`, against "Compose for me" and the strongest team
/// kept as it is. A step moves the tier's foe levels by 3, its IV floor by 4, and from 3 steps its battles by one foe; a boss and a
/// Mid-Boss only by their level (3) and their IVs (4).
enum PlaceDifficulty {
    static func step(of placeID: String) -> Int { steps[placeID] ?? 0 }

    static let steps: [String: Int] = [
        "relicCastle": -4,
        "splitDecisionRuins": -4,
        "casseroyaLake": -2,
        "lumioseCity": -3,
        "thriftyMegamartAbandonedSite": -2,
        "cobaltCoastlands": -1,
        "islandCave": -2,
        "ancientTomb": -1,
        "ruinsOfHope": -2,
        "dynaTreeHill": -3,
        "wistfulFields": -1,
        "spearPillar": -1,
        "teamFlareSecretHq": -2,
        "slumberingWeald": -1,
        "energyPlant": -2,
        "areaZero": -2,
        "silphCo": 1,
        "libertyGarden": 1,
        "giantChasm": 1,
        "celadonGameCorner": 1,
        "oldChateau": 2,
        "asadoDesert": 2,
        "birthIsland": 3,
        "farawayIsland": 3,
        "ruinsOfConflict": 2,
        "desertRuins": 1,
        "firescourgeShrine": 1,
        "ruinsOfLife": 2,
        "flowerParadise": 4,
        "ruinsOfAbundance": 4,
        "weatherInstitute": 2,
        "okoyaForest": 4,
        "southernIsland": -3,
        "crimsonMirelands": -1,
        "ceruleanCave": -1,
        "altarOfTheMoone": -2,
        "safariZone": 2,
        "skyPillar": 2,
        "dreadedDen": 3,
        "lakeAcuity": -1,
        "newmoonIsland": -1,
        "burnedTower": -1,
        "forina": -1,
        "snowpointTemple": -1,
        "loyaltyPlaza": -1,
        "hallOfOrigin": -1,
        "aetherParadise": -2,
        "oniMountain": -2,
        "victoryRoadKanto": -2,
        "victoryRoadUnova": -3,
        "fusionLab.kanto": -2,
        "fusionLab.johto": -1,
        "fusionLab.hoenn": -1,
        "fusionLab.sinnoh": -2,
        "fusionLab.unova": -3,
    ]
}

extension Dungeon {
    func foeLevels(_ levels: ClosedRange<Int>) -> ClosedRange<Int> {
        min(100, max(1, levels.lowerBound + 3 * foeStep))...min(100, max(1, levels.upperBound + 3 * foeStep))
    }

    func foeIVFloor(_ floor: Int) -> Int { min(31, max(0, floor + 4 * foeStep)) }

    func foeCount(_ count: Int) -> Int {
        foeStep >= 3 ? min(4, count + 1) : foeStep <= -3 ? max(1, count - 1) : count
    }
}
