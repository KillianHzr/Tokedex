import Foundation

/// The wild Pokémon of the v2 places, keyed by the `id` of `scripts/dungeon-places/places.tsv`.
enum PlaceWilds {
    private static let byPlace: [String: [Int]] = {
        var places: [String: [Int]] = [:]
        for line in table.split(separator: "\n") {
            let f = line.split(separator: "|", omittingEmptySubsequences: false)
            guard f.count == 2 else { continue }
            places[String(f[0])] = f[1].split(separator: ",").compactMap { Int($0) }
        }
        return places
    }()

    /// The place's wild species as PokéAPI's encounter tables give them, minus those the app cannot fight with and the
    /// legendary and mythical ones. A place with none left takes the type theme of its bosses, which are keys of
    /// `SpeciesBattleTable.all`.
    static func wild(placeID: String, tier: DungeonTier, bosses: [Int]) -> [Int] {
        let own = (byPlace[placeID] ?? []).filter { SpeciesBattleTable.all[$0] != nil && SpeciesInfo.all[$0]?.isLegendary != true }
        if !own.isEmpty { return own }
        var types: [PokemonType] = []
        for boss in bosses {
            for type in SpeciesBattleTable.all[boss]?.types ?? [] where !types.contains(type) { types.append(type) }
        }
        return DungeonCatalog.themed(types, tier: tier)
    }
}
