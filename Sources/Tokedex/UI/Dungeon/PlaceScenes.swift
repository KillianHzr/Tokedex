import Foundation

/// The scene of each place of the new dungeons, by its `places.tsv` id. A place without an entry takes the provisional
/// scene: giving it its own is one line of `own`.
enum PlaceScenes {
    static let own: [String: DungeonScene] = [
        "viridianForest": DungeonScene(draw: DungeonSprites.viridianForestLore, still: 0),
        "diglettsCave": DungeonScene(draw: DungeonSprites.diglettsCaveLore, still: 0),
        "mtMoon": DungeonScene(draw: DungeonSprites.mtMoonLore, still: 0),
        "pokemonTower": DungeonScene(draw: DungeonSprites.pokemonTowerLore, still: 0),
        "dragonsDen": DungeonScene(draw: DungeonSprites.dragonsDenLore, still: 0),
        "powerPlant": DungeonScene(draw: DungeonSprites.powerPlantLore, still: 0),
        "seafoamIslands": DungeonScene(draw: DungeonSprites.seafoamIslandsLore, still: 0),
        "ceruleanCave": DungeonScene(draw: DungeonSprites.ceruleanCaveLore, still: 0),
        "victoryRoadKanto": DungeonScene(draw: DungeonSprites.victoryRoadKantoLore, still: 0),
        "ruinsOfAlph": DungeonScene(draw: DungeonSprites.ruinsOfAlphLore, still: 0),
        "hallOfOrigin": DungeonScene(draw: DungeonSprites.hallOfOriginLore, still: 0),
    ].merging(kantoJohto) { own, _ in own }
    .merging(hoennSinnoh) { own, _ in own }
    .merging(unovaKalosAlola) { own, _ in own }
    .merging(galarHisuiPaldea) { own, _ in own }

    static let provisional = DungeonScene(draw: DungeonSprites.provisionalPlace, still: 0)

    static func scene(_ placeID: String) -> DungeonScene { own[placeID] ?? provisional }
}
