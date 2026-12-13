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

extension DungeonID {
    func isIn(_ catalog: DungeonCatalogKind) -> Bool {
        switch catalog {
        case .legacy: !isPlace
        case .new: !DungeonID.legacyIDs.contains(self)
        }
    }
}

extension CompanionStore {
    /// Whether a dungeon belongs to what the player sees: the Legacy Dungeons on the toggle's one side, the places on the
    /// other, the challenges, the hideouts and the Lab on both. Saved lines of the other side stay in the save.
    func showsInCatalog(_ id: DungeonID) -> Bool { id.isIn(dungeonCatalog) }

    /// The catalog the Dungeons tab shows (Q4, Q6): fixed when a save first lacks it, then only `leaveLegacyDungeons`
    /// changes it.
    var dungeonCatalog: DungeonCatalogKind { state.dungeons.catalog }

    /// The toggle is there only for a player still on the Legacy Dungeons (Q8).
    var showsLegacyToggle: Bool { dungeonCatalog == .legacy && !legacyIsClosed }

    /// Whether the closing day has come (Q9), by the store's clock.
    var legacyIsClosed: Bool {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        guard let closing = calendar.date(from: DungeonCatalog.legacyClosing) else { return false }
        return currentDate >= closing
    }

    /// An expedition in a Legacy Dungeon holds the player on them; a challenge's, a hideout's or the Lab's does not (Q7).
    var canLeaveLegacy: Bool {
        guard dungeonCatalog == .legacy else { return false }
        return !DungeonCatalog.legacy.contains { $0.id == expedition?.dungeon }
    }

    func leaveLegacyDungeons() {
        guard canLeaveLegacy else { return }
        payOutLegacyMedals()
        changeDungeons {
            $0.catalog = .new
            if let result = $0.lastResult, DungeonID.legacyIDs.contains(result.dungeon) { $0.lastResult = nil }
        }
        persist()
    }

    /// From the closing day on, moves the player as the toggle does, once no expedition holds them on the Legacy
    /// Dungeons (Q9): read at launch and at each update, so a save opened after the date moves at once.
    func settleLegacyClosing() {
        guard legacyIsClosed else { return }
        leaveLegacyDungeons()
    }
}
