import Foundation

/// The scene of each place of the new dungeons, by its `places.tsv` id. A place without an entry takes the provisional
/// scene: giving it its own is one line of `own`.
enum PlaceScenes {
    static let own: [String: DungeonScene] = [
        "viridianForest": DungeonScene(draw: DungeonSprites.viridianForest, still: 0),
        "diglettsCave": DungeonScene(draw: DungeonSprites.diglettsCave, still: 0.42),
        "mtMoon": DungeonScene(draw: DungeonSprites.mtMoon, still: 0),
        "pokemonTower": DungeonScene(draw: DungeonSprites.pokemonTower, still: 0),
        "dragonsDen": DungeonScene(draw: DungeonSprites.dragonsDenLore, still: 0),
        "powerPlant": DungeonScene(draw: DungeonSprites.powerPlant, still: 0),
        "seafoamIslands": DungeonScene(draw: DungeonSprites.seafoamIslands, still: 0),
        "ceruleanCave": DungeonScene(draw: DungeonSprites.ceruleanCave, still: 0),
        "victoryRoadKanto": DungeonScene(draw: DungeonSprites.victoryRoad, still: 0),
        "ruinsOfAlph": DungeonScene(draw: DungeonSprites.ruinsOfAlphLore, still: 0),
        "hallOfOrigin": DungeonScene(draw: DungeonSprites.hallOfOriginLore, still: 0),
    ].merging(kantoJohto) { own, _ in own }
    .merging(hoennSinnoh) { own, _ in own }
    .merging(unovaKalosAlola) { own, _ in own }
    .merging(galarHisuiPaldea) { own, _ in own }

    static let provisional = DungeonScene(draw: DungeonSprites.provisionalPlace, still: 0)

    static func scene(_ placeID: String) -> DungeonScene { own[placeID] ?? provisional }
}
