import Foundation
@testable import Tokedex

/// What the Fusion Dungeons ask at their door (F25, F26), for the tests that go in.
enum FusionLabDoor {
    /// Six different fusions sharing their body.
    static let six = [1, 7, 16, 19, 25, 41].map { FusionKey(head: $0, body: 4) }

    static func graduated(_ keys: [FusionKey], at date: Date) -> [GraduatedFusion] {
        keys.enumerated().map { index, key in
            GraduatedFusion(id: GraduatedFusion.idPrefix + "f\(index)", key: key, isShiny: false, rarity: .rare, nature: .modest,
                            profile: PokemonProfile.generate(seed: UInt64(index)), caughtAt: date)
        }
    }

    static func winTier4(_ region: DungeonRegion, _ state: inout CompanionState) {
        for place in DungeonPlace.all where place.region == region && place.tier == .t4 && place.isOnLadder {
            state.dungeons.wins[DungeonID(place: place.id).rawValue] = 1
        }
    }
}

extension CompanionStore {
    var graduatedFusionIDs: [String] { dungeonCandidates.filter { $0.fusion != nil }.map(\.id) }
}
