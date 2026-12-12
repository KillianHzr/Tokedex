import Foundation

/// The catalog a player explores: the Legacy Dungeons until they leave them, the new dungeons after (one way).
enum DungeonCatalogKind: String, Codable, Sendable {
    case legacy, new
}

/// The groups of the new dungeons' list, in the order the list shows them.
enum DungeonRegion: String, CaseIterable, Codable, Sendable {
    case kanto, johto, hoenn, sinnoh, unova, kalos, alola, galar, hisui, paldea
}

extension DungeonCatalog {
    /// The day the Legacy Dungeons close, written in the release (provisional until the release's date is set).
    static let legacyClosing = DateComponents(year: 2027, month: 1, day: 15)
}

extension CompanionStore {
    /// The catalog the Dungeons tab shows (Q4, Q6): fixed when a save first lacks it, then only `leaveLegacyDungeons`
    /// changes it.
    var dungeonCatalog: DungeonCatalogKind { state.dungeons.catalog }

    /// The toggle is there only for a player still on the Legacy Dungeons (Q8).
    var showsLegacyToggle: Bool { dungeonCatalog == .legacy }

    /// An expedition in a Legacy Dungeon holds the player on them; a challenge's, a hideout's or the Lab's does not (Q7).
    var canLeaveLegacy: Bool {
        guard dungeonCatalog == .legacy else { return false }
        return !DungeonCatalog.legacy.contains { $0.id == expedition?.dungeon }
    }

    func leaveLegacyDungeons() {
        guard canLeaveLegacy else { return }
        payOutLegacyMedals()
        changeDungeons { $0.catalog = .new }
        persist()
    }
}
