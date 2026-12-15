import Foundation

/// The places that open only on some days of the week, as in the games (Q80): the day is read in Paris (Q81), and only the
/// departure waits for it (Q83).
enum PlaceOpenDays {
    /// `Calendar` weekdays, Sunday being 1.
    static let weekdays: [String: [Int]] = [
        "valleyWindworks": [6],
        "unionCave": [6],
        "nationalPark": [3, 5, 7],
    ]

    static func contains(_ date: Date, in days: [Int]) -> Bool {
        days.contains(DungeonCatalog.parisCalendar.component(.weekday, from: date))
    }
}

extension DungeonPlace {
    /// Whether the place counts to open the next tier of its region: not a hidden one, not one with open days (Q82).
    var isOnLadder: Bool { !isHidden && PlaceOpenDays.weekdays[id] == nil }
}

extension DungeonUnlock {
    var isOpenDays: Bool {
        if case .openDays = self { return true }
        return false
    }
}

extension L {
    /// The days a place opens on, the names from the system calendar in the player's language.
    func placeOpenDays(_ days: [Int]) -> String {
        let formatter = DateFormatter()
        formatter.locale = lang.displayLocale
        formatter.calendar = Calendar(identifier: .gregorian)
        let symbols = formatter.standaloneWeekdaySymbols ?? []
        func day(_ weekday: Int) -> String { symbols.indices.contains(weekday - 1) ? symbols[weekday - 1] : "" }
        func list(_ names: [String]) -> String {
            let listFormatter = ListFormatter()
            listFormatter.locale = lang.displayLocale
            return listFormatter.string(from: names) ?? names.joined(separator: ", ")
        }
        let names = days.map(day)
        return t("\(list(names))에 열림",
                 "Open on \(list(names))",
                 "\(list(names))に開く",
                 "Abierto \(list(names.map { "el " + $0 }))",
                 "Ouvert \(list(names.map { "le " + $0 }))",
                 "Aberto \(list(days.map { ($0 == 1 || $0 == 7 ? "no " : "na ") + day($0) }))",
                 "Geöffnet am \(list(names))",
                 "Открыто: \(list(names))")
    }
}
