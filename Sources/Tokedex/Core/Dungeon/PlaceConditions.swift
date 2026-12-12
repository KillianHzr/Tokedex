import Foundation

/// The conditions by Pokémon (Q46): what a place's bosses wait for, and a place none of whose bosses can come out yet.
extension CompanionStore {
    /// The bosses of a dungeon that can come out now: those whose required species were all beaten in the new dungeons.
    func availableBosses(_ id: DungeonID) -> [Int] {
        let dungeon = DungeonCatalog.dungeon(id)
        return dungeon.bosses.filter { boss in
            (dungeon.conditions[boss] ?? []).allSatisfy(state.dungeons.beatInPlace)
        }
    }

    /// Whether a place has bosses held back by a condition and none that can come out.
    func isClosedByConditions(_ id: DungeonID) -> Bool {
        !DungeonCatalog.dungeon(id).conditions.isEmpty && availableBosses(id).isEmpty
    }

    /// The species still to beat before a place opens, empty when it is not closed by a condition.
    func missingSpecies(_ id: DungeonID) -> [Int] {
        guard isClosedByConditions(id) else { return [] }
        let conditions = DungeonCatalog.dungeon(id).conditions
        var missing: [Int] = []
        for species in DungeonCatalog.dungeon(id).bosses.flatMap({ conditions[$0] ?? [] })
        where !state.dungeons.beatInPlace(species) && !missing.contains(species) {
            missing.append(species)
        }
        return missing
    }
}

extension L {
    var placeConditionIntro: String {
        t("먼저 쓰러뜨리기:", "Beat first:", "先に倒す：", "Vence primero:", "Battre d'abord :", "Vença primeiro:",
          "Zuerst besiegen:", "Сначала победить:")
    }
}
