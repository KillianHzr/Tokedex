import Foundation

/// The catalog a player explores: the Legacy Dungeons until they leave them, the new dungeons after (one way).
enum DungeonCatalogKind: String, Codable, Sendable {
    case legacy, new
}

/// The groups of the new dungeons' list, in the order the list shows them.
enum DungeonRegion: String, CaseIterable, Codable, Sendable {
    case kanto, johto, hoenn, sinnoh, unova, kalos, alola, galar, hisui, paldea

    /// Its species' generation, Hisui's being Galar's.
    var generation: Int {
        switch self {
        case .kanto: 1
        case .johto: 2
        case .hoenn: 3
        case .sinnoh: 4
        case .unova: 5
        case .kalos: 6
        case .alola: 7
        case .galar, .hisui: 8
        case .paldea: 9
        }
    }
}

extension DungeonCatalog {
    /// The day the new dungeons open (Q74) and the day the Legacy Dungeons close (Q9, Q79): midnight in Paris.
    static let opening = DateComponents(year: 2027, month: 1, day: 1)
    static let legacyClosing = DateComponents(year: 2027, month: 2, day: 1)

    static let parisCalendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Paris")!
        return calendar
    }()

    static func date(of day: DateComponents) -> Date { parisCalendar.date(from: day)! }
}

extension DungeonID {
    func isIn(_ catalog: DungeonCatalogKind) -> Bool {
        switch catalog {
        case .legacy: !isPlace && !isFusionLab
        case .new: !isLegacy
        }
    }
}

extension CompanionStore {
    /// Whether a dungeon belongs to what the player sees: the Legacy Dungeons on the toggle's one side, the places on the
    /// other, the challenges, the hideouts and the Lab on both. Saved lines of the other side stay in the save.
    func showsInCatalog(_ id: DungeonID) -> Bool { id.isIn(dungeonCatalog) }

    /// The catalog the Dungeons tab shows (Q4, Q6): the Legacy Dungeons for everyone until the opening day, then the one
    /// fixed at the first read from that day (Q8, `settleDungeonDates`); only `leaveLegacyDungeons` changes it after.
    var dungeonCatalog: DungeonCatalogKind {
        guard newDungeonsAreOpen else { return .legacy }
        return state.dungeons.catalog ?? firstCatalog
    }

    /// The toggle is there only for a player still on the Legacy Dungeons (Q8), once the new dungeons are open.
    var showsLegacyToggle: Bool { newDungeonsAreOpen && dungeonCatalog == .legacy && !legacyIsClosed }

    /// Whether the opening day has come (Q74), by the store's clock.
    var newDungeonsAreOpen: Bool { currentDate >= DungeonCatalog.date(of: DungeonCatalog.opening) }

    /// Whether the closing day has come (Q9), by the store's clock.
    var legacyIsClosed: Bool { currentDate >= DungeonCatalog.date(of: DungeonCatalog.legacyClosing) }

    /// A player with a win in a Legacy Dungeon, or on an expedition in one, stays on them (Q8).
    private var firstCatalog: DungeonCatalogKind {
        let holdsOnLegacy = DungeonID.allCases.contains { $0.isLegacy && (state.dungeons.wins($0) > 0 || expedition?.dungeon == $0) }
        return holdsOnLegacy ? .legacy : .new
    }

    /// An expedition in a Legacy Dungeon holds the player on them; a challenge's or a hideout's does not (Q7).
    var canLeaveLegacy: Bool {
        guard newDungeonsAreOpen, dungeonCatalog == .legacy else { return false }
        return !(expedition?.dungeon.isLegacy ?? false)
    }

    /// `keepsResult`: on the closing day, the return of the expedition that held the player there is still to read.
    func leaveLegacyDungeons(keepsResult: Bool = false) {
        guard canLeaveLegacy else { return }
        payOutLegacyMedals()
        changeDungeons {
            $0.catalog = .new
            if !keepsResult, let result = $0.lastResult, result.dungeon.isLegacy { $0.lastResult = nil }
        }
        persist()
    }

    /// Acts on the two days by the clock, at launch, at each update and when the popover opens: from the opening day on,
    /// fixes the catalog on its first read (Q8); from the closing day on, moves the player as the toggle does, once no
    /// expedition holds them on the Legacy Dungeons (Q9).
    func settleDungeonDates() {
        VillainRoster.current = .at(currentDate)
        if newDungeonsAreOpen { returnUniqueItemsFromHideouts() }
        if newDungeonsAreOpen, state.dungeons.catalog == nil {
            let kind = firstCatalog
            changeDungeons { $0.catalog = kind }
            persist()
        }
        guard legacyIsClosed else { return }
        leaveLegacyDungeons(keepsResult: true)
    }
}
