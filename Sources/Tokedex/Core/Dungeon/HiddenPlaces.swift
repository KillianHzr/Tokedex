import Foundation

extension DungeonID {
    private static let hiddenPlaces = Set(DungeonPlace.all.filter(\.isHidden).map { DungeonID(place: $0.id) })

    /// A place of the new dungeons that shows only with a Treasure Map in the Bag (Q52).
    var isHiddenPlace: Bool { Self.hiddenPlaces.contains(self) }
}

extension CompanionStore {
    /// The Treasure Maps an entry spends, beside its Legendary Keys: the Ruins of Alph and the hidden places take one.
    func mapsToEnter(_ id: DungeonID) -> Int {
        id == .ruinsOfAlph || id.isHiddenPlace ? 1 : 0
    }
}
