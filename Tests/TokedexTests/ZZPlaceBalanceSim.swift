import XCTest
@testable import Tokedex

/// Ticket 16 (Q67), and the Fusion Dungeons at ticket 32 (F12): in each v2 place, the share of expeditions won by the
/// team "Compose for me" keeps and by the strongest team kept as it is, on a synthetic save sized for a player reaching
/// that tier.
///
///     PTB_PLACE_SIM=1 [PTB_PLACE_RUNS=200] [PTB_PLACE_TIERS=3,4] [PTB_PLACE_ONLY=id,id] [PTB_PLACE_OUT=<file>] \
///         swift test --filter ZZPlaceBalanceSim
@MainActor
final class ZZPlaceBalanceSim: XCTestCase {
    func testPlaces() throws {
        let env = ProcessInfo.processInfo.environment
        guard env["PTB_PLACE_SIM"] != nil else { throw XCTSkip("set PTB_PLACE_SIM to run the campaign") }
        let runs = Int(env["PTB_PLACE_RUNS"] ?? "") ?? 200
        let tiers = Set((env["PTB_PLACE_TIERS"] ?? "").split(separator: ",").compactMap { Int($0) })
        let only = Set((env["PTB_PLACE_ONLY"] ?? "").split(separator: ",").map(String.init))
        var lines: [String] = []
        for place in DungeonCatalog.places + DungeonCatalog.fusionLabs where (tiers.isEmpty || tiers.contains(place.tier.rawValue))
            && (only.isEmpty || only.contains(place.id.rawValue)) {
            let result = PlaceBalance.measure(place, runs: runs)
            let line = String(format: "%@\tT%d\t%.1f\t%.1f\t%d\t%@", place.id.rawValue, place.tier.rawValue,
                              100 * result.composer, 100 * result.fixed, runs, result.fixedKeepsRules ? "kept" : "broken")
            print("PLACE \(line)")
            lines.append(line)
        }
        if let path = env["PTB_PLACE_OUT"] {
            try lines.joined(separator: "\n").appending("\n").write(toFile: path, atomically: true, encoding: .utf8)
        }
    }
}

enum PlaceBalance {
    static let graduates: [DungeonTier: Int] = [.t1: 12, .t2: 30, .t3: 60, .t4: 120, .t5: 200]

    static func measure(_ dungeon: Dungeon, runs: Int, dex: [DexEntry]? = nil) -> (composer: Double, fixed: Double, fixedKeepsRules: Bool) {
        let dex = dex ?? referenceDex(for: dungeon.tier)
        let targets = dungeon.bosses.count <= 8 ? dungeon.bosses.map { PokemonTypeData.types(forSpeciesID: $0) } : []
        let pool = dex.compactMap { entry -> (candidate: DungeonCandidate, spec: BattlerSpec)? in
            DungeonTeamBuilder.spec(for: entry, theme: dungeon.themeTypes, bosses: targets).map { (DungeonCandidate(entry), $0) }
        }
        let size = dungeon.teamSize
        let start = DungeonTeamBuilder.searchStart(pool, dungeon: dungeon, size: size, rules: dungeon.rules)
        let bench = start.bench.map {
            DungeonTeamBuilder.ComposeChoice.Pick(candidate: $0.candidate,
                                                  member: ExpeditionMember(entryID: $0.candidate.entryID, spec: $0.spec))
        }
        let choice = DungeonTeamBuilder.ComposeChoice(
            teams: start.teams.map { $0.map { ExpeditionMember(entryID: $0.candidate.entryID, spec: $0.spec) } },
            dungeon: dungeon, boss: nil, bench: bench, rules: dungeon.rules)
        let composed = choice.run()
        let fixed = strongest(dex, size: size)
        let candidates = fixed.compactMap { member in dex.first { $0.id == member.entryID }.map(DungeonCandidate.init) }
        return (winRate(composed, dungeon: dungeon, runs: runs), winRate(fixed, dungeon: dungeon, runs: runs),
                DungeonTeamRules.isValid(candidates, size: size, rules: dungeon.rules))
    }

    /// The team the player keeps whatever the place: the highest stat totals, one per species, moves picked outside any place.
    static func strongest(_ dex: [DexEntry], size: Int) -> [ExpeditionMember] {
        let specs = dex.compactMap { entry in DungeonTeamBuilder.spec(for: entry).map { (entry, $0) } }
        func power(_ spec: BattlerSpec) -> Double {
            let s = spec.stats
            return Double(s.hp + s.attack + s.defense + s.specialAttack + s.specialDefense + s.speed)
                + Double(max(s.attack, s.specialAttack)) / 2
        }
        var seen = Set<Int>()
        return specs.sorted { power($0.1) > power($1.1) }
            .filter { seen.insert($0.1.speciesID).inserted }
            .prefix(size).map { ExpeditionMember(entryID: $0.0.id, spec: $0.1) }
    }

    static func winRate(_ team: [ExpeditionMember], dungeon: Dungeon, runs: Int) -> Double {
        guard !team.isEmpty else { return 0 }
        let chunks = stride(from: 0, to: runs, by: 8).map { ($0, min($0 + 8, runs)) }
        let results = BattleEngine.parallelMap(chunks) { chunk in
            (chunk.0..<chunk.1).reduce(0) { $0 + DungeonTeamBuilder.play(team: team, dungeon: dungeon, run: $1, seed: 1_000_003).wins }
        }
        return Double(results.reduce(0, +)) / Double(runs)
    }

    /// A player reaching `tier`: final stages at level 100, mostly Commons, IVs at random.
    static func referenceDex(for tier: DungeonTier) -> [DexEntry] {
        var random = BattleRandom(seed: 42 &+ UInt64(tier.rawValue))
        let finals = SpeciesInfo.all.keys.filter { $0 <= 1025 && SpeciesInfo.isFinal($0) && SpeciesBattleTable.all[$0] != nil }.sorted()
        var entries: [DexEntry] = []
        while entries.count < graduates[tier, default: 60] {
            let id = finals[random.below(finals.count)]
            let rarity = SpeciesInfo.lineRarity(of: id)
            let keep: Int = switch rarity {
            case .common: 100
            case .uncommon: 50
            case .rare: 25
            case .legendary: 5
            }
            guard random.below(100) < keep, !entries.contains(where: { $0.finalID == id }) else { continue }
            var profile = PokemonProfile.generate(seed: random.next())
            profile.level = 100
            var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: rarity,
                                 caughtAt: Date(timeIntervalSince1970: 0))
            entry.profile = profile
            entry.isShiny = random.below(64) == 0
            entries.append(entry)
        }
        return entries
    }
}
