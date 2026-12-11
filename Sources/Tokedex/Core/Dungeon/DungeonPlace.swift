import Foundation

/// A place of the new dungeons: what one line of `scripts/dungeon-places/places.tsv` declares, `DungeonCatalog.places`
/// builds its dungeon from it. Its wild Pokémon come from `PlaceWilds`, its team size from its tier, and it has no team rule (Q64).
struct DungeonPlace: Sendable {
    /// The `id` of `places.tsv`.
    let id: String
    let region: DungeonRegion
    let tier: DungeonTier
    let bosses: [Int]
    let themeTypes: [PokemonType]
    let unlocks: [DungeonUnlock]
    var secrets: [ExpeditionBoss] = []
    let name: @Sendable (L) -> String
    let scene: DungeonScene
}

extension DungeonPlace {
    static let all: [DungeonPlace] = [viridianForest]

    static let viridianForest = DungeonPlace(
        id: "viridianForest", region: .kanto, tier: .t1, bosses: [25], themeTypes: [.bug, .grass, .electric],
        unlocks: [.graduated(6)],
        name: DungeonCatalog.named("상록숲", "Viridian Forest", "トキワのもり", "Bosque Verde", "Forêt de Jade", "Viridian Forest",
                                   "Vertania-Wald", "Viridian Forest"),
        scene: DungeonScene(draw: DungeonSprites.viridianForest, still: 0))
}
