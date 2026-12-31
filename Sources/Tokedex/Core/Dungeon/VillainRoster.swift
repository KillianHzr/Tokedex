import Foundation

/// Which hideouts stand (Q100): the five of before the opening day, then the eleven with their rules. The store sets
/// `current` from its clock (`settleDungeonDates`).
enum VillainRoster: Sendable {
    case original, eleven

    static func at(_ date: Date) -> VillainRoster {
        date >= DungeonCatalog.date(of: DungeonCatalog.opening) ? .eleven : .original
    }

    nonisolated(unsafe) static var current = VillainRoster.eleven

    var teams: [VillainTeam] { self == .eleven ? VillainTeam.allCases : [.skull, .magma, .aqua, .galactic, .rocket] }
}
