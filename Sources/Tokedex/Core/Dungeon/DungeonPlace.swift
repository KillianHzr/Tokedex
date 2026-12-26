import Foundation

/// A place of the new dungeons: what one line of `scripts/dungeon-places/places.tsv` declares (`DungeonPlace.all`, written
/// by `scripts/generate-places.py`), `DungeonCatalog.places` builds its dungeon from it. Its wild Pokémon come from
/// `PlaceWilds`, its team size from its tier, its team rule from `PlaceRules`. Bosses are keys of `SpeciesBattleTable.all`.
struct DungeonPlace: Sendable {
    /// The `id` of `places.tsv`.
    let id: String
    let region: DungeonRegion
    let tier: DungeonTier
    /// Whether its entry costs a Legendary Key: a place with a legendary or mythical boss.
    let needsKey: Bool
    /// Shown only to a player holding a Treasure Map (ticket 9).
    let isHidden: Bool
    /// The boss one is drawn from: the table's notables and legendaries.
    let bosses: [Int]
    /// A mixed place's notables: the boss at mid-way (ticket 11).
    let midBosses: [Int]
    /// The legendaries a game puts there, other than its own (ticket 10).
    let secretBosses: [Int]
    /// A boss that only comes out once these were beaten (ticket 12).
    let conditions: [Int: [Int]]
    let name: @Sendable (L) -> String
    let scene: DungeonScene
}
