import Foundation

/// Prof. Oak's dungeon advice on the new dungeons (Q51), after the same share of tokens and the same odds as on the
/// Legacy Dungeons: the first win of the region nearest to opening its next tier, a challenge, a boss still wanted, a
/// Pokémon to beat for a condition (Q46), then the Hall of Origin.
extension CompanionStore {
    private static let hallOfOriginID = DungeonID(place: "hallOfOrigin")

    var oakPlaceDungeon: OakDungeon? {
        var offering = OakOffering()
        func offer(_ id: DungeonID, _ reason: OakDungeon.Reason, atLeast least: Double = Self.oakDungeonWin) -> OakDungeon? {
            oakOffer(id, reason, atLeast: least, in: &offering)
        }
        let open = DungeonPlace.all.sorted { $0.tier < $1.tier }.map { DungeonID(place: $0.id) }
            .filter { isListed($0) && isDungeonOpen($0) && oakHolds(keyAndMapFor: $0) }
        for id in oakLadderPlaces where open.contains(id) {
            if let advice = offer(id, .firstWin) { return advice }
        }
        for id in [DungeonID.weekly, .daily] where canEnter(id) {
            if let advice = offer(id, .challenge) { return advice }
        }
        for id in open.reversed() where id != Self.hallOfOriginID && availableBosses(id).contains { oakWantsBoss($0, form: dungeonInfo(id).bossForms[$0]) } {
            if let advice = offer(id, .boss) { return advice }
        }
        let closed = DungeonPlace.all.map { DungeonID(place: $0.id) }
            .filter { isListed($0) && state.dungeons.wins($0) == 0 && isClosedByConditions($0) }
        for target in closed {
            let missing = missingSpecies(target)
            for id in open.reversed() where availableBosses(id).contains(where: missing.contains) {
                if let advice = offer(id, .condition(opens: target)) { return advice }
            }
        }
        if open.contains(Self.hallOfOriginID), availableBosses(Self.hallOfOriginID).contains { oakWantsBoss($0, form: dungeonInfo(Self.hallOfOriginID).bossForms[$0]) } {
            return offer(Self.hallOfOriginID, .hall, atLeast: Self.oakHallWin)
        }
        return nil
    }

    /// The unwon places of each region's lowest unfinished tier, the region with the fewest left first. A region on its
    /// last tier has no next one to open.
    private var oakLadderPlaces: [DungeonID] {
        var regions: [(left: Int, order: Int, ids: [DungeonID])] = []
        for (order, region) in DungeonRegion.allCases.enumerated() {
            let places = DungeonPlace.all.filter { $0.region == region && $0.isOnLadder }
            let unwon = places.filter { state.dungeons.wins(DungeonID(place: $0.id)) == 0 }
            guard let current = unwon.map(\.tier).min(), places.contains(where: { $0.tier > current }) else { continue }
            let ids = unwon.filter { $0.tier == current }.map { DungeonID(place: $0.id) }
            regions.append((ids.count, order, ids))
        }
        return regions.sorted { ($0.left, $0.order) < ($1.left, $1.order) }.flatMap(\.ids)
    }

    /// A place with a legendary is advised only with a Legendary Key in the Bag (Q66), a hidden one with a Treasure Map too.
    private func oakHolds(keyAndMapFor id: DungeonID) -> Bool {
        guard let place = DungeonPlace.all.first(where: { DungeonID(place: $0.id) == id }) else { return false }
        return (!place.needsKey || itemCount(.legendaryKey) >= max(keysToEnter(id), 1))
            && (!place.isHidden || itemCount(.treasureMap) >= mapsToEnter(id))
    }
}
