import Foundation

/// The Dungeons achievements (Q32 A, rewards chosen 2026-11-02): a medal per tier, claimed in steps, one per dungeon
/// won once and one for the whole tier. The Ruins of Alph stay out: a secret until a Treasure Map shows them.
enum DungeonMedals {
    static func medal(_ tier: DungeonTier) -> ItemKind {
        switch tier {
        case .t1: .discoveryMedal
        case .t2: .adventureMedal
        case .t3: .expertMedal
        case .t4: .legendsMedal
        case .t5: .originMedal
        }
    }

    /// The tier's dungeons a medal asks for, in the tab's order.
    static func dungeons(_ tier: DungeonTier) -> [DungeonID] {
        DungeonCatalog.legacy.filter { $0.tier == tier && !$0.id.isOffTheTiers }.map(\.id)
    }

    /// Whether this step is the whole tier rather than one dungeon.
    static func isWholeTier(_ tier: DungeonTier, step: Int) -> Bool { step > dungeons(tier).count }

    /// One step per dungeon (numbered from 1), then the whole tier when it has more than one. A dungeon's goal is one
    /// of its bosses beaten; the tier's, one boss of each.
    static func goals(_ tier: DungeonTier) -> [(generation: Int, goal: SpeciesGoal)] {
        let list = dungeons(tier).map(DungeonCatalog.dungeon)
        var goals = list.enumerated().map { ($0.offset + 1, SpeciesGoal($0.element.bosses, needed: 1)) }
        if list.count > 1 { goals.append((list.count + 1, SpeciesGoal(list.compactMap(\.bosses.first)))) }
        return goals
    }

    /// What a step puts in the Bag (validated 2026-11-02, modest and never a Legendary Key): a dungeon a ball or a
    /// Capsule, the whole tier an egg or a Gold Capsule.
    static func rewards(_ tier: DungeonTier, step: Int) -> [(kind: ItemKind, count: Int)] {
        isWholeTier(tier, step: step) ? wholeReward(tier) : dungeonReward(tier)
    }

    private static func wholeReward(_ tier: DungeonTier) -> [(kind: ItemKind, count: Int)] {
        switch tier {
        case .t1: [(.pokemonEgg, 1)]
        case .t2: [(.uncommonEgg, 1)]
        case .t3: [(.rareEgg, 1)]
        case .t4, .t5: [(.goldCapsule, 1)]
        }
    }

    private static func dungeonReward(_ tier: DungeonTier) -> [(kind: ItemKind, count: Int)] {
        switch tier {
        case .t1: [(.greatBall, 1)]
        case .t2, .t3: [(.ultraBall, 1)]
        case .t4: [(.silverCapsule, 1)]
        case .t5: [(.goldCapsule, 1)]
        }
    }

    // MARK: The new dungeons' medals (Q44)

    static func medal(_ region: DungeonRegion) -> ItemKind {
        switch region {
        case .kanto: .kantoMedal
        case .johto: .johtoMedal
        case .hoenn: .hoennMedal
        case .sinnoh: .sinnohMedal
        case .unova: .unovaMedal
        case .kalos: .kalosMedal
        case .alola: .alolaMedal
        case .galar: .galarMedal
        case .hisui: .hisuiMedal
        case .paldea: .paldeaMedal
        }
    }

    /// The region's places a medal asks for, in the list's order; the hidden ones stay out.
    static func places(_ region: DungeonRegion) -> [DungeonPlace] {
        DungeonPlace.all.filter { $0.region == region && !$0.isHidden }
    }

    /// One step per place (numbered from 1), then the region, whose stand-in ids are the places' step numbers.
    static func goals(_ region: DungeonRegion) -> [(generation: Int, goal: SpeciesGoal)] {
        let count = places(region).count
        var goals = (0..<count).map { ($0 + 1, SpeciesGoal([$0 + 1])) }
        if count > 1 { goals.append((count + 1, SpeciesGoal(Array(1...count)))) }
        return goals
    }

    /// The steps whose place had one of its bosses beaten: the final ones, the mid-way ones and the secrets.
    static func beatenSteps(_ region: DungeonRegion, in progress: DungeonProgress) -> Set<Int> {
        Set(places(region).enumerated().filter { _, place in
            (place.bosses + place.midBosses + place.secretBosses).contains { key in
                let species = SpeciesBattleTable.all[key]?.speciesID ?? key
                return progress.bossesBeaten.contains(DungeonProgress.bossKey(DungeonID(place: place.id), species))
            }
        }.map { $0.offset + 1 })
    }

    /// A place a ball or a Capsule by its tier, the region an egg or a Gold Capsule by its highest.
    static func rewards(_ region: DungeonRegion, step: Int) -> [(kind: ItemKind, count: Int)] {
        let places = places(region)
        if step > places.count { return wholeReward(places.map(\.tier).max() ?? .t1) }
        return dungeonReward(places[step - 1].tier)
    }
}

extension ItemKind {
    /// The tier a Dungeons medal stands for; nil for any other item.
    var dungeonTier: DungeonTier? {
        switch self {
        case .discoveryMedal: .t1
        case .adventureMedal: .t2
        case .expertMedal: .t3
        case .legendsMedal: .t4
        case .originMedal: .t5
        default: nil
        }
    }

    /// The region a new dungeons' medal stands for; nil for any other item.
    var dungeonRegion: DungeonRegion? { DungeonRegion.allCases.first { DungeonMedals.medal($0) == self } }
}

/// The Battle Forms Medal (2026-11-02): a step at 5, 15, 30, 60 and 100 battle forms won, then at every one, each a
/// modest reward, the Master Ball last.
enum BattleFormsMedal {
    static let steps = [5, 15, 30, 60, 100, BattleForms.all.count]

    static let goals: [(generation: Int, goal: SpeciesGoal)] = steps.enumerated().map {
        ($0.offset + 1, SpeciesGoal(BattleForms.all.map(\.pokemonID), needed: $0.element))
    }

    static func rewards(step: Int) -> [(kind: ItemKind, count: Int)] {
        switch step {
        case 1: [(.ultraBall, 2)]
        case 2: [(.silverCapsule, 1)]
        case 3: [(.goldCapsule, 1)]
        case 4: [(.rareEgg, 1)]
        case 5: [(.legendaryEgg, 1)]
        default: [(.masterBall, 1)]
        }
    }
}

extension CompanionStore {
    /// A Legacy Dungeons medal belongs to the Legacy catalog, a region's to the new one; any other item always shows.
    func showsMedal(_ kind: ItemKind) -> Bool {
        if kind.dungeonTier != nil { return dungeonCatalog == .legacy }
        if kind.dungeonRegion != nil { return dungeonCatalog == .new }
        return true
    }

    /// Puts in the Bag what every Legacy Dungeons medal step won and not claimed gives, once (Q17): the passage to the
    /// new dungeons and the Legacy Dungeons' closing both call it.
    func payOutLegacyMedals() {
        var paid = false
        for tier in DungeonTier.allCases {
            let goals = DungeonMedals.goals(tier)
            for step in medalTiers(tier, goals) where step.isReady {
                grantRegionTier(DungeonMedals.medal(tier), generation: step.generation)
                paid = true
            }
        }
        if paid { persist() }
    }
}
