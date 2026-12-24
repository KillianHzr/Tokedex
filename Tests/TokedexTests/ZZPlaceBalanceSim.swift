import XCTest
@testable import Tokedex

/// Ticket 43 (Q156), and the Fusion Dungeons at ticket 32 (F12): in each v2 place, the share of expeditions won by the
/// team "Compose for me" keeps and by the strongest team kept as it is, on synthetic saves: a player who has opened the
/// next tier, or one with PTB_PLACE_DEX graduates (6, 12, 30, 60 and 120 reach T1 to T5).
///
///     PTB_PLACE_SIM=1 [PTB_PLACE_RUNS=100] [PTB_PLACE_DEX=60] [PTB_PLACE_DRAWS=1,2,3] [PTB_PLACE_TIERS=3,4] \
///         [PTB_PLACE_ONLY=id,id] [PTB_PLACE_OUT=<file>] swift test --filter ZZPlaceBalanceSim
@MainActor
final class ZZPlaceBalanceSim: XCTestCase {
    func testPlaces() throws {
        let env = ProcessInfo.processInfo.environment
        guard env["PTB_PLACE_SIM"] != nil else { throw XCTSkip("set PTB_PLACE_SIM to run the campaign") }
        let runs = Int(env["PTB_PLACE_RUNS"] ?? "") ?? 100
        let graduates = Int(env["PTB_PLACE_DEX"] ?? "")
        let draws = (env["PTB_PLACE_DRAWS"] ?? "1,2,3").split(separator: ",").compactMap { UInt64($0) }
        let tiers = Set((env["PTB_PLACE_TIERS"] ?? "").split(separator: ",").compactMap { Int($0) })
        let only = Set((env["PTB_PLACE_ONLY"] ?? "").split(separator: ",").map(String.init))
        var lines: [String] = []
        for place in DungeonCatalog.places + DungeonCatalog.fusionLabs where (tiers.isEmpty || tiers.contains(place.tier.rawValue))
            && (only.isEmpty || only.contains(place.id.rawValue)) {
            let saves = place.id.isFusionLab ? [PlaceBalance.referenceDex(for: place.tier)]
                : draws.map { PlaceBalance.drawnDex(graduates ?? PlaceBalance.graduatesAfter[place.tier]!, draw: $0) }
            let results = saves.map { PlaceBalance.measure(place, runs: runs, dex: $0) }
            func mean(_ rate: (PlaceBalance.Result) -> Double) -> Double { 100 * results.map(rate).reduce(0, +) / Double(results.count) }
            let line = String(format: "%@\tT%d\t%.1f\t%.1f\t%d\t%d/%d", place.id.rawValue, place.tier.rawValue,
                              mean(\.composer), mean(\.fixed), runs, results.filter(\.fixedKeepsRules).count, results.count)
            print("PLACE \(line)")
            lines.append(line)
        }
        if let path = env["PTB_PLACE_OUT"] {
            try lines.joined(separator: "\n").appending("\n").write(toFile: path, atomically: true, encoding: .utf8)
        }
    }
}

enum PlaceBalance {
    typealias Result = (composer: Double, fixed: Double, fixedKeepsRules: Bool)

    static let graduates: [DungeonTier: Int] = [.t1: 12, .t2: 30, .t3: 60, .t4: 120, .t5: 200]
    /// The graduates of a player who has opened the tier after this one.
    static let graduatesAfter: [DungeonTier: Int] = [.t1: 30, .t2: 60, .t3: 120, .t4: 200, .t5: 400]

    static func measure(_ dungeon: Dungeon, runs: Int, dex: [DexEntry]) -> Result {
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

    /// A save of `count` graduates drawn by capture rate, as the app draws its eggs: one final stage per line, at level 100.
    static func drawnDex(_ count: Int, draw: UInt64) -> [DexEntry] {
        var random = BattleRandom(seed: 9_000 &+ draw)
        let finals = SpeciesInfo.all.keys.filter {
            $0 <= 1025 && $0 != 132 && SpeciesInfo.isFinal($0) && SpeciesBattleTable.all[$0] != nil
        }.sorted()
        let lines = Dictionary(grouping: finals, by: SpeciesInfo.baseID(of:))
        let bases = lines.keys.sorted()
        let weights = bases.map { SpeciesInfo.all[$0].map { $0.isLegendary ? 3 : $0.captureRate } ?? 0 }
        let total = weights.reduce(0, +)
        var taken = Set<Int>(), entries: [DexEntry] = []
        while entries.count < count {
            var roll = random.below(total), pick = 0
            while roll >= weights[pick] { roll -= weights[pick]; pick += 1 }
            let base = bases[pick]
            let final = lines[base]![random.below(lines[base]!.count)]
            guard taken.insert(base).inserted else { continue }
            var profile = PokemonProfile.generate(seed: random.next())
            profile.level = 100
            var entry = DexEntry(baseID: base, finalID: final, chainOrder: [final], rarity: SpeciesInfo.lineRarity(of: base),
                                 caughtAt: Date(timeIntervalSince1970: 0))
            entry.profile = profile
            entries.append(entry)
        }
        return entries
    }
}
