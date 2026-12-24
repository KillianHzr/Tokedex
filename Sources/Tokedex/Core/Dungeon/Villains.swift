import Foundation

/// The villains' teams (issue #180, the owner, 2026-11-10): one may ambush the player for an item of the Bag. Beaten, it
/// flies off with nothing; winning, it takes the item to its hideout, a dungeon of the item's tier whose leader keeps it
/// until a team gets it back.
enum VillainTeam: String, Codable, Sendable, CaseIterable {
    /// One team for each organization of the games (Q87): the five first stay as saved, Team Rocket of Johto is the one
    /// under its Admins, Team Star keeps one hideout for its five bases.
    case skull, magma, aqua, galactic, rocket, plasma, flare, aether, macroCosmos, star, missFortunes

    /// Q94: the tier by threat, Team Rocket of Kanto alone at the top.
    var tier: DungeonTier {
        switch self {
        case .skull, .star, .missFortunes: .t1
        case .magma: .t2
        case .aqua: VillainRoster.current == .eleven ? .t2 : .t3
        case .aether, .macroCosmos: .t3
        case .galactic, .plasma, .flare: .t4
        case .rocket: .t5
        }
    }

    /// The teams that go for an item of this tier.
    static func teams(for tier: DungeonTier) -> [VillainTeam] {
        allCases.filter { $0.tier == tier && VillainRoster.current.teams.contains($0) }
    }

    /// The team that goes for an item of this tier: one of its tier's, all alike (Q88).
    static func team(for tier: DungeonTier, random: inout BattleRandom) -> VillainTeam {
        let teams = teams(for: tier)
        return teams.count == 1 ? teams[0] : teams[random.below(teams.count)]
    }

    var themeTypes: [PokemonType] {
        switch self {
        case .skull: [.poison, .bug]
        case .magma: [.fire, .ground]
        case .aqua: [.water, .dark]
        case .galactic: [.poison, .steel]
        case .rocket: [.poison, .normal]
        case .plasma: [.dark, .ghost]
        case .flare: [.fire, .dark]
        case .aether: [.fairy, .psychic]
        case .macroCosmos: [.steel, .electric]
        case .star: [.dark, .fairy]
        case .missFortunes: [.ghost, .poison]
        }
    }

    /// The grunts' Pokémon, as in their games (Q92).
    var grunts: [Int] {
        switch self {
        case .skull: [758, 748, 42, 89, 168, 760]
        case .magma: [262, 323, 324, 110, 42, 219]
        case .aqua: [262, 319, 342, 73, 42, 279]
        case .galactic: [435, 454, 432, 437, 42, 426]
        case .rocket: [20, 24, 42, 89, 110, 97]
        case .plasma: [505, 510, 551, 568, 504, 559]
        case .flare: [42, 510, 559, 453, 262, 317]
        case .aether: [233, 210, 466, 508, 97, 80]
        case .macroCosmos: [52, 208, 303, 530, 597, 632]
        case .star: [228, 198, 734, 944, 332, 435]
        case .missFortunes: [111, 112, 92, 93, 459, 453]
        }
    }

    /// The leader's three at the end of the hideout, their ace first, taken from the leader's team in the games (Q92):
    /// Giovanni keeps his Mewtwo in its armor (Q95), Persian of Let's Go and Nidoking of Red and Blue.
    var leaderTeam: [Int] {
        switch self {
        case .skull: [768, 168, 127]
        case .magma: VillainRoster.current == .eleven ? [323, 169, 383] : [323, 169, 262]
        case .aqua: VillainRoster.current == .eleven ? [319, 169, 382] : [319, 342, 73]
        case .galactic: VillainRoster.current == .eleven ? [461, 430, 483] : [461, 430, 130]
        case .rocket: VillainRoster.current == .eleven ? [53, 34, 150] : [150, 53, 34]
        case .plasma: [635, 625, 644]
        case .flare: [130, 668, 717]
        case .aether: [350, 36, 429]
        case .macroCosmos: [879, 589, 601]
        case .star: [700, 197, 134]
        case .missFortunes: [94, 460, 454]
        }
    }

    var hideoutID: DungeonID {
        switch self {
        case .skull: .skullHideout
        case .magma: .magmaHideout
        case .aqua: .aquaHideout
        case .galactic: .galacticHideout
        case .rocket: .rocketHideout
        case .plasma: .plasmaHideout
        case .flare: .flareHideout
        case .aether: .aetherHideout
        case .macroCosmos: .macroCosmosHideout
        case .star: .starHideout
        case .missFortunes: .missFortunesHideout
        }
    }

    /// The leader's three as they stand: Giovanni's Mewtwo in its armor (the owner, 2026-11-10), the others as usual.
    var leaderForms: [PokemonForm?] {
        guard self == .rocket else { return [nil, nil, nil] }
        return VillainRoster.current == .eleven ? [nil, nil, ArmoredMewtwo.form] : [ArmoredMewtwo.form, nil, nil]
    }

    /// The leader's Pokémon shown as the hideout's boss: their legendary, else their ace (Q111).
    var bossIndex: Int {
        leaderTeam.firstIndex { SpeciesGoal.legendaries.contains($0) || SpeciesGoal.ultraBeasts.contains($0) } ?? 0
    }

    var leaderPortrait: String { "villain-art-\(rawValue)-leader" }

    /// The grunt's bust: Team Star has none, one of its five bosses stands for it (Q98), and one of the two younger
    /// Miss Fortunes sisters for them (Q125), the same for one ambush.
    func gruntPortrait(seed: UInt64) -> String {
        switch self {
        case .star: "villain-art-star-grunt-\(seed % Self.starBosses)"
        case .missFortunes: "villain-art-missFortunes-grunt-\(seed % Self.missFortunesSisters)"
        default: "villain-art-\(rawValue)-grunt"
        }
    }

    private static let starBosses: UInt64 = 5
    private static let missFortunesSisters: UInt64 = 2

    /// The team's color, for its cards.
    var rgb: (red: Double, green: Double, blue: Double) {
        switch self {
        case .skull: (0.55, 0.55, 0.62)
        case .magma: (0.90, 0.32, 0.14)
        case .aqua: (0.16, 0.45, 0.90)
        case .galactic: (0.38, 0.58, 0.72)
        case .rocket: (0.86, 0.16, 0.20)
        case .plasma: (0.45, 0.32, 0.68)
        case .flare: (0.92, 0.26, 0.38)
        case .aether: (0.86, 0.68, 0.18)
        case .macroCosmos: (0.25, 0.72, 0.60)
        case .star: (0.72, 0.30, 0.74)
        case .missFortunes: (0.30, 0.55, 0.50)
        }
    }

    /// The games' own drawings of them, from WikiDex; the Miss Fortunes' come from the Trading Card Game.
    static let portraits: [String: VillainPortrait] = {
        func art(_ file: String, thumb: Int? = nil, crop: PortraitCrop? = nil) -> VillainPortrait {
            let base = "https://images.wikidexcdn.net/mwuploads/wikidex/"
            let name = file.split(separator: "/").last ?? ""
            return VillainPortrait(url: thumb.map { "\(base)thumb/\(file)/\($0)px-\(name)" } ?? base + file, crop: crop)
        }
        return [
            "villain-art-rocket-leader": art(
                "8/85/latest/20171102220728/Giovanni_USUL.png", thumb: 500, crop: PortraitCrop(x: 0.261, y: 0.013, width: 0.655)),
            "villain-art-rocket-grunt": art(
                "7/76/latest/20240322211037/Reclutas_Team_Rocket_RfVh.png", thumb: 800, crop: PortraitCrop(x: 0.509, y: 0.002, width: 0.358)),
            "villain-art-aqua-leader": art(
                "9/9a/latest/20220326175918/Aquiles_ROZA.png", thumb: 400, crop: PortraitCrop(x: 0.19, y: 0, width: 0.697)),
            "villain-art-aqua-grunt": art(
                "9/98/latest/20140612164822/Reclutas_del_Equipo_Aqua_ROZA.png", thumb: 600, crop: PortraitCrop(x: 0.019, y: 0.03, width: 0.462)),
            "villain-art-magma-leader": art(
                "7/72/latest/20220326180416/Magno_ROZA.png", thumb: 500, crop: PortraitCrop(x: 0.202, y: 0, width: 0.607)),
            "villain-art-magma-grunt": art(
                "3/3b/latest/20140612162656/Reclutas_del_Equipo_Magma_ROZA.png", thumb: 800, crop: PortraitCrop(x: 0.061, y: 0.014, width: 0.377)),
            "villain-art-galactic-leader": art("6/63/latest/20190807051813/Helio.png", thumb: 400),
            "villain-art-galactic-grunt": art(
                "8/8f/latest/20240322205832/Soldados_Equipo_Galaxia_%28DPPt%29.png", thumb: 800, crop: PortraitCrop(x: 0.146, y: 0, width: 0.448)),
            "villain-art-skull-leader": art(
                "5/5c/latest/20160814174852/Guzm%C3%A1n.png", thumb: 400, crop: PortraitCrop(x: 0.107, y: 0.013, width: 0.791)),
            "villain-art-skull-grunt": art(
                "9/92/latest/20160816012222/Reclutas_del_Team_Skull.png", thumb: 800, crop: PortraitCrop(x: 0.571, y: 0.092, width: 0.406)),
            "villain-art-plasma-leader": art(
                "4/43/latest/20120714034132/Ilustraci%C3%B3n_de_Ghechis_N2B2.png", crop: PortraitCrop(x: 0.013, y: 0.003, width: 0.615)),
            "villain-art-plasma-grunt": art(
                "1/1d/latest/20240322211808/Reclutas_del_Equipo_Plasma_N2B2.png", thumb: 600, crop: PortraitCrop(x: 0.052, y: 0.234, width: 0.472)),
            "villain-art-flare-leader": art("9/94/latest/20251212152949/Lysson.png", thumb: 400),
            "villain-art-flare-grunt": art(
                "8/8d/latest/20240322205507/Reclutas_del_Team_Flare.png", thumb: 800, crop: PortraitCrop(x: 0.42, y: 0.284, width: 0.364)),
            "villain-art-aether-leader": art(
                "4/40/latest/20220415231154/Samina.png", thumb: 500, crop: PortraitCrop(x: 0.222, y: 0, width: 0.684)),
            "villain-art-aether-grunt": art(
                "0/06/latest/20160906134844/Empleados_de_la_Fundaci%C3%B3n_%C3%86ther.png", crop: PortraitCrop(x: 0.524, y: 0.02, width: 0.418)),
            "villain-art-macroCosmos-leader": art(
                "4/4f/latest/20220315044343/Rose.png", thumb: 500, crop: PortraitCrop(x: 0.2, y: 0, width: 0.664)),
            "villain-art-macroCosmos-grunt": art(
                "f/f3/latest/20190710122655/Olivia.png", thumb: 500, crop: PortraitCrop(x: 0.187, y: 0.013, width: 0.636)),
            "villain-art-star-leader": art(
                "2/23/latest/20220803133611/Noa.png", thumb: 500, crop: PortraitCrop(x: 0.316, y: 0.003, width: 0.663)),
            "villain-art-star-grunt-0": art(
                "d/d3/latest/20230112204011/An%C3%A1n.png", thumb: 400, crop: PortraitCrop(x: 0.126, y: 0, width: 0.806)),
            "villain-art-star-grunt-1": art(
                "e/e8/latest/20220907135012/Melo.png", thumb: 500, crop: PortraitCrop(x: 0.102, y: 0.003, width: 0.67)),
            "villain-art-star-grunt-2": art(
                "1/12/latest/20230112203514/Henzo.png", thumb: 500, crop: PortraitCrop(x: 0.083, y: 0, width: 0.667)),
            "villain-art-star-grunt-3": art(
                "5/52/latest/20230112203705/Gus.png", thumb: 400, crop: PortraitCrop(x: 0.057, y: 0, width: 0.692)),
            "villain-art-star-grunt-4": art(
                "2/2d/latest/20230112203654/Erin.png", thumb: 500, crop: PortraitCrop(x: 0.044, y: 0, width: 0.674)),
            "villain-art-missFortunes-leader": art("0/06/latest/20220506204655/Jara.png"),
            "villain-art-missFortunes-grunt-0": art("e/e9/latest/20220506204807/Zarza.png"),
            "villain-art-missFortunes-grunt-1": art("5/5a/latest/20220506204715/Ortiga.png"),
        ]
    }()
}

/// Where a portrait is downloaded from, and the figure kept of it.
struct VillainPortrait: Sendable {
    var url: String
    var crop: PortraitCrop?
}

/// The part of a picture kept, in fractions of its size, down to its bottom edge.
struct PortraitCrop: Sendable, Equatable {
    var x: Double
    var y: Double
    var width: Double
}

/// A team waiting on Home for the player to defend an item (no time limit), then how it went.
struct VillainAmbush: Codable, Sendable, Equatable, Identifiable {
    /// The day it came and the item, unique: thefts add up (the owner, 2026-11-10).
    var id: String
    var team: VillainTeam
    /// `ItemKind.rawValue`, and how many of it.
    var item: String
    var count: Int
    var at: Date
    var seed: UInt64
    var grunts: [Int]
    /// Nil until the player defends; then whether they won.
    var won: Bool?
    var battle: ExpeditionBattle?
    /// "Later": a low banner on Home until it is settled, never gone before (the owner, 2026-11-10).
    var collapsed: Bool?

    var kind: ItemKind? { ItemKind(rawValue: item) }
    var tier: DungeonTier { kind.flatMap(VillainRules.tier) ?? .t1 }
    var gruntPortrait: String { team.gruntPortrait(seed: seed) }
}

/// What a team took to its hideout, given back when its leader falls.
struct VillainStash: Codable, Sendable, Equatable {
    var team: VillainTeam
    var items: [String: Int]
    /// The hideout's tier: its team's.
    var tier: DungeonTier { team.tier }
}

enum VillainRules {
    /// Every day, at a minute drawn between 8:00 and 17:30 (the owner, 2026-11-13: "1 fois par jour mais à une heure
    /// random entre 8h et 17h30"; one day in three at most before, a rule he never asked for).
    static let earliestMinute = 8 * 60
    static let latestMinute = 17 * 60 + 30

    /// What an item is worth to a thief: the hideout's tier. Nil: never stolen (badges, medals, form rewards, whose
    /// steps are counted apart).
    static func tier(of kind: ItemKind) -> DungeonTier? {
        switch kind {
        case .rareCandy, .oranBerry, .sitrusBerry, .greatBall, .revive: return .t1
        case .ultraBall, .maxRevive, .mint, .silverCapsule, .pokemonEgg, .uncommonEgg, .explorerChest, .treasureMap:
            return .t2
        case .rareEgg, .goldCapsule, .legendaryKey, .fossilEgg: return .t3
        case .masterBall, .legendaryEgg, .typeNullEgg, .birthdayEgg, .wishingPiece: return .t4
        default: break
        }
        if VillainRoster.current == .eleven {
            switch kind {
            case .fusionCandy: return .t1
            case .fusionEgg, .uncommonFusionEgg, .dnaReverser: return .t2
            case .rareFusionEgg: return .t3
            case .legendaryFusionEgg, .superSplicers: return .t4
            default: break
            }
        }
        if kind.stoneType != nil { return .t2 }
        if EventEgg(item: kind) != nil { return .t3 }
        guard kind.isPassive, !kind.isRegional, kind.moreFormsSpecies == nil else { return nil }
        // The achievements' artifacts are the big prize; the Shop's a step below.
        return kind.isAchievement ? .t5 : .t4
    }

    /// The draw's weights by tier, among the tiers the Bag holds: Team Skull most often, Team Rocket the rarest (the
    /// owner, 2026-12-04: "un pourcentage de chance d'apparition chacune et ça tire au hasard", Rocket plus rare).
    static let tierWeights: [DungeonTier: Int] = [.t1: 40, .t2: 27, .t3: 18, .t4: 10, .t5: 5]

    /// How many they take (the owner, 2026-11-16: "les vols les moins oufs plus chiants"): half the stack of an
    /// everyday item, three at least and twenty at most; up to three of a T2 item; one of anything else. Three of an
    /// everyday item and one of the rest before.
    static func count(of kind: ItemKind, have: Int) -> Int {
        switch tier(of: kind) {
        case .t1?: min(have, min(20, max(3, have / 2)))
        case .t2?: min(have, 3)
        default: min(have, 1)
        }
    }

    /// What the leader's chest holds: one draw (the owner, 2026-11-17: "des pourcentages de drops parmi plusieurs drops
    /// possibles", a sure Master Ball or Legendary Egg was too much).
    enum ChestDrop: Hashable, Sendable {
        case items(ItemKind, Int)
        /// Giovanni's armor, worn by a Mewtwo as a battle form (`ArmoredMewtwo.battleForm`).
        case armoredMewtwo
    }

    /// The leader's chest by tier, its weights per thousand: one item of about the hideout's price to twice it, the
    /// Master Ball as rare as in a dungeon of the tier, the armor one chest in a hundred at the Kanto Team Rocket leader's only (Q95).
    static func leaderChestTable(_ team: VillainTeam) -> [(drop: ChestDrop, weight: Int)] {
        var table = tierChestTable(team.tier)
        if team == .rocket { table.append((.armoredMewtwo, 10)) }
        return table
    }

    private static func tierChestTable(_ tier: DungeonTier) -> [(drop: ChestDrop, weight: Int)] {
        switch tier {
        case .t1: [(.items(.rareCandy, 1), 500), (.items(.greatBall, 1), 300), (.items(.sitrusBerry, 2), 200)]
        case .t2: [(.items(.ultraBall, 1), 400), (.items(.mint, 2), 250), (.items(.silverCapsule, 1), 200),
                   (.items(.uncommonEgg, 1), 150)]
        case .t3: [(.items(.rareCandy, 2), 350), (.items(.legendaryKey, 1), 250), (.items(.goldCapsule, 1), 250),
                   (.items(.rareEgg, 1), 150)]
        // A Wishing Piece at T4 and T5, from the Rare Egg's share (the owner, 2026-11-25).
        case .t4: [(.items(.rareEgg, 1), 400), (.items(.wishingPiece, 1), 50), (.items(.legendaryKey, 1), 300),
                   (.items(.goldCapsule, 1), 220), (.items(.masterBall, 1), 30)]
        case .t5: [(.items(.rareEgg, 1), 400), (.items(.wishingPiece, 1), 50), (.items(.goldCapsule, 2), 290),
                   (.items(.legendaryEgg, 1), 150), (.items(.masterBall, 1), 100)]
        }
    }

    /// The leader's chest: one drop of its tier's table; the armor only to a player who has a Mewtwo to wear it and has
    /// not won it yet (the owner, 2026-11-17), its share then drawn among the others.
    static func drawLeaderChest(_ team: VillainTeam, armorAllowed: Bool, random: inout BattleRandom) -> ChestDrop {
        let table = leaderChestTable(team).filter { armorAllowed || $0.drop != .armoredMewtwo }
        var roll = random.below(table.reduce(0) { $0 + $1.weight })
        for entry in table {
            if roll < entry.weight { return entry.drop }
            roll -= entry.weight
        }
        return table[0].drop
    }

    /// What may be abandoned to a team: anything but an artifact, which they can never keep for good.
    static func canAbandon(_ kind: ItemKind) -> Bool { !kind.isPassive }

    /// The minute of the day (`yyyy-MM-dd`) they come at, from midnight, the same all day on every launch: FNV-1a, as the
    /// merchant's. The team is the one of the item it takes (`VillainTeam.team(for:)`).
    static func minute(_ day: String) -> Int {
        var random = random(day)
        return earliestMinute + random.below(latestMinute - earliestMinute + 1)
    }

    static func random(_ text: String) -> BattleRandom {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in "villain:\(text)".utf8 { hash = (hash ^ UInt64(byte)) &* 0x100_0000_01b3 }
        return BattleRandom(seed: hash)
    }

    /// The item a team goes for, and how many: a tier by its weight among those the Bag holds, then one of its items.
    /// `runLoot` (a team just back from a dungeon, the owner, 2026-11-16: snatch what it carries before it is used) only
    /// tips the item chosen inside the drawn tier toward one the run brought; the team still comes by its weight, so a
    /// run full of Rare Candy no longer means Team Skull every time (the owner, 2026-12-04).
    static func target(_ bag: [ItemKind: Int], runLoot: ExpeditionLoot? = nil,
                       random: inout BattleRandom) -> (kind: ItemKind, count: Int)? {
        let held = bag.filter { $0.value > 0 && tier(of: $0.key) != nil }.keys.sorted { $0.rawValue < $1.rawValue }
        let byTier = Dictionary(grouping: held) { tier(of: $0) ?? .t1 }
        let tiers = DungeonTier.allCases.filter { byTier[$0] != nil }
        let total = tiers.reduce(0) { $0 + (tierWeights[$1] ?? 0) }
        guard total > 0 else { return nil }
        func brought(_ kind: ItemKind) -> Bool {
            guard let loot = runLoot else { return false }
            return (loot.items[kind.rawValue] ?? 0) > 0 || (kind == .rareCandy && loot.candies > 0)
        }
        var roll = random.below(total)
        for tier in tiers {
            let weight = tierWeights[tier] ?? 0
            if roll < weight, let items = byTier[tier] {
                let fresh = items.filter(brought)
                if !fresh.isEmpty {
                    let kind = fresh[random.below(fresh.count)]
                    let carried = (runLoot?.items[kind.rawValue] ?? 0) + (kind == .rareCandy ? (runLoot?.candies ?? 0) : 0)
                    return (kind, min(count(of: kind, have: bag[kind] ?? 0), max(1, carried)))
                }
                let kind = items[random.below(items.count)]
                return (kind, count(of: kind, have: bag[kind] ?? 0))
            }
            roll -= weight
        }
        return nil
    }

    /// Three grunts' Pokémon, none twice.
    static func grunts(_ team: VillainTeam, random: inout BattleRandom) -> [Int] {
        var pool = team.grunts
        var picked: [Int] = []
        while picked.count < 3, !pool.isEmpty { picked.append(pool.remove(at: random.below(pool.count))) }
        return picked
    }

    /// The ambush's base HP and stats before it is scaled to the defender (`CompanionStore.ambushBoost`): they come three
    /// against six, so each stands longer, more so for a precious item (the owner: "faut pas que tu les battes tout le
    /// temps"). This is only the starting point of the bisection; the tier's difficulty is `ambushTargetWin`.
    static func ambushFactors(_ tier: DungeonTier) -> (hp: Double, stats: Double) {
        switch tier {
        case .t1: (2.6, 1.15)
        case .t2: (2.8, 1.19)
        case .t3: (3.0, 1.23)
        case .t4: (3.2, 1.27)
        case .t5: (3.4, 1.31)
        }
    }

    /// The share of chases the defending team should win, by tier (the owner, 2026-12-04: beaten 100 % of the time, "faut
    /// que les teams soient adaptées à l'équipe que tu envoies ... le même ou très proche pourcentage de chance de gagner
    /// peu importe l'équipe"). A precious item is harder to get back. Team Rocket (T5) is never fought
    /// (`CompanionStore.defendAgainstAmbush`), so its value is unused.
    static func ambushTargetWin(_ tier: DungeonTier) -> Double {
        switch tier {
        case .t1: 0.75
        case .t2: 0.67
        case .t3: 0.58
        case .t4: 0.50
        case .t5: 0.50
        }
    }

    /// `boost` scales both HP and stats, how `CompanionStore.ambushBoost` tunes the grunts to the team that defends.
    static func gruntSpecs(_ species: [Int], tier: DungeonTier, seed: UInt64, boost: Double = 1) -> [BattlerSpec] {
        var random = BattleRandom(seed: seed)
        let (hp, stats) = ambushFactors(tier)
        return species.enumerated().compactMap { i, id in
            let ivs = (0..<6).map { _ in 16 + random.below(16) }
            return BattlerSpec.make(id: "grunt-\(i)-\(id)", speciesID: id, level: 100, ivs: ivs,
                                    hpFactor: hp * boost, statFactor: stats * boost)
        }
    }

    /// The leader's three at the hideout's end, each a boss of its tier at two thirds of a lone boss's HP (three in a row),
    /// Giovanni's legendary as one (`ExpeditionEngine.bossSpec`).
    static func leaderSpecs(_ team: VillainTeam, tier: DungeonTier, random: inout BattleRandom) -> [BattlerSpec] {
        var specs: [BattlerSpec] = []
        for (i, id) in team.leaderTeam.enumerated() {
            let form = team.leaderForms[i]
            guard var spec = ExpeditionEngine.bossSpec(ExpeditionBoss(speciesID: id, form: form, isShiny: false), tier: tier,
                                                       random: &random) else { continue }
            spec.id = "leader-\(i)-\(id)"
            if !(team.tier == .t5 && SpeciesInfo.all[id]?.isLegendary ?? false) {
                spec.stats.hp = max(1, spec.stats.hp * 2 / 3)
                spec.hp = spec.stats.hp
            }
            specs.append(spec)
        }
        return specs
    }

    /// The hideout as a dungeon: its tier's floors and team size, no rule, the team's Pokémon on its floors, its
    /// leader's legendary or ace as the boss (`bossIndex`; all three fight, `leaderSpecs`).
    static func hideout(_ team: VillainTeam) -> Dungeon {
        let tier = team.tier
        let size = tier == .t1 ? 3 : tier == .t2 ? 4 : 6
        return Dungeon(id: team.hideoutID, tier: tier, teamSize: size, rules: [], themeTypes: team.themeTypes,
                       wild: team.grunts, bosses: [team.leaderTeam[team.bossIndex]], unlocks: [],
                       name: { $0.villainHideoutName(team) }, scene: DungeonScene(draw: DungeonSprites.hideout(team), still: 0))
    }
}

/// Team Rocket's armored Mewtwo (the owner, 2026-11-10: "le mewtwo de la team rocket avec l'armure", for Giovanni).
/// Neither PokéAPI nor Showdown has it: its sprite is Pokémon GO's render (PokeMiners), its battle data Mewtwo's own
/// (`SpeciesBattleTable.data` falls back to the species for a form it does not know).
enum ArmoredMewtwo {
    static let speciesID = 150
    static let form = PokemonForm("armor")
    static let spriteURL = "https://raw.githubusercontent.com/PokeMiners/pogo_assets/master/Images/Pokemon%20-%20256x256/Addressable%20Assets/pm150.fA.icon.png"

    static func matches(speciesID: Int, form: PokemonForm?) -> Bool { speciesID == Self.speciesID && form == Self.form }

    /// The battle form a Mewtwo may wear once Team Rocket's chest gave it (the owner, 2026-11-17).
    static let battleForm = BattleForm(pokemonID: speciesID, speciesID: speciesID, form: form, formID: 0, kind: .armor,
                                       isLegendary: true, isAnimated: false)
}
