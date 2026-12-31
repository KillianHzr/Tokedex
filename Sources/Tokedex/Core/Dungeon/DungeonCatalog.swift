import Foundation

/// A dungeon's tier: its length in tokens, its floors, its wild Pokémon's levels, and the keys its entry costs.
enum DungeonTier: Int, Codable, Sendable, CaseIterable, Comparable {
    case t1 = 1, t2, t3, t4, t5

    static func < (lhs: DungeonTier, rhs: DungeonTier) -> Bool { lhs.rawValue < rhs.rawValue }

    var floors: Int {
        switch self {
        case .t1: 5
        case .t2: 8
        case .t3: 10
        case .t4: 12
        case .t5: 15
        }
    }

    /// Q2: a tier costs what a graduation of the same rank costs (T1 a Common's, T4 a Legendary's); T5 half as much
    /// again (R11, 900M at today's difficulty).
    func cost(difficulty: Double) -> Int {
        switch self {
        case .t1: PokemonBalance.scaled(PokemonBalance.graduationTotal(.common), by: difficulty)
        case .t2: PokemonBalance.scaled(PokemonBalance.graduationTotal(.uncommon), by: difficulty)
        case .t3: PokemonBalance.scaled(PokemonBalance.graduationTotal(.rare), by: difficulty)
        case .t4: PokemonBalance.scaled(PokemonBalance.graduationTotal(.legendary), by: difficulty)
        case .t5: PokemonBalance.scaled(PokemonBalance.graduationTotal(.legendary) * 3 / 2, by: difficulty)
        }
    }

    /// The wild Pokémon's levels: close to the team's 100 from the start, or a full Pokédex never notices them.
    var wildLevels: ClosedRange<Int> {
        switch self {
        case .t1: 55...65
        case .t2: 70...80
        case .t3: 85...95
        case .t4: 95...100
        case .t5: 90...100
        }
    }

    /// The least IV a wild Pokémon has; a trainer's ten more.
    var foeIVFloor: Int {
        switch self {
        case .t1: 0
        case .t2: 5
        case .t3: 10
        case .t4: 15
        case .t5: 10
        }
    }

    /// How many wild Pokémon a battle shows, one of these drawn: more of them deeper.
    var wildCounts: [Int] {
        switch self {
        case .t1: [1, 1, 1, 1, 2, 2, 2, 2, 3, 3]
        case .t2: [1, 1, 2, 2, 2, 2, 3, 3, 3, 3]
        // The Hall of Origin's length and its shinies-only team are its test: its floors fight as T3's.
        case .t3, .t5: [1, 2, 2, 2, 3, 3, 3, 3, 3, 3]
        case .t4: [2, 2, 3, 3, 3, 3, 3, 3, 3, 3]
        }
    }

    /// Legendary Keys spent at the entry (R10, R11): one for a T4 and, since 2026-11-09, one for the Hall of Origin too
    /// (the owner: three keys and its price came to about 5B tokens before a strong team even reached Arceus).
    var keys: Int {
        switch self {
        case .t4, .t5: 1
        default: 0
        }
    }
}

/// What a team must be (Q7): the families of rules, a dungeon combining one or two.
enum DungeonRule: Codable, Sendable, Hashable {
    case noLegendary
    case atMostOneLegendary
    case onlyLegendaries
    /// The starter lines of the nine regions (`CollectorBonus.starterLines`).
    case onlyStarters
    /// Every member shares a type.
    case sharedType
    /// Every member from one region, by its generation.
    case oneRegion
    /// Every member from this region, the place's own (Q154); a fusion by its head.
    case onlyRegion(DungeonRegion)
    /// Every member a fusion (F27).
    case onlyFusions
    case maxRarity(Rarity)
    case bannedType(PokemonType)
    case onlyShinies
    /// Each member shiny or in a battle form (the Hall of Origin, the owner, 2026-11-10).
    case shinyOrBattleForm
    /// At least this many shinies in the team.
    case atLeastShinies(Int)
    /// At least one member in one of these battle forms, shiny or not.
    case needsBattleForm([BattleFormKind])

    /// A rule the whole team meets only once enough members are in: a team being formed does not break it yet.
    var isTeamMinimum: Bool {
        switch self {
        case .atLeastShinies, .needsBattleForm: true
        default: false
        }
    }
}

/// What opens a dungeon (Q27).
enum DungeonUnlock: Codable, Sendable, Hashable {
    /// Graduated Pokémon, not sent off.
    case graduated(Int)
    /// A dungeon won once.
    case won(DungeonID)
    /// A dungeon of this tier won, any of them (the daily and weekly dungeons, 2026-11-02).
    case wonTier(DungeonTier)
    /// Every dungeon of this tier won once, the Ruins of Alph and the challenges aside: what opens the next tier (the
    /// owner, 2026-11-05; one dungeon of it did before).
    case wonEvery(DungeonTier)
    /// Every place of this tier in this region won once, the hidden ones aside (Q48).
    case wonRegionTier(DungeonRegion, DungeonTier)
    /// Evolution lines with a graduated Pokémon.
    case linesGraduated(Int)
    /// Legendary Pokémon graduated.
    case legendariesGraduated(Int)
    /// These bosses beaten somewhere.
    case beatBosses([Int])
    /// A Treasure Map in the Bag, spent at the entry (the Ruins of Alph).
    case treasureMap
    /// Every boss of these dungeons beaten and caught (Mt. Coronet's door, the owner 2026-11-10).
    case caughtBosses([DungeonID])
    /// A legendary or mythical still to find, the Ruins of Alph's boss (the owner, 2026-11-25).
    case legendaryLeft
    /// A fusion graduated, the Cinnabar Lab's door (Killian, 2026-12-09).
    case fusionGraduated
    /// This many different fusions graduated, those a team may hold together: a Fusion Dungeon's door (F26).
    case fusionsGraduated(Int)
    /// Open only on these weekdays (`Calendar` numbering), read in Paris (Q80, Q81).
    case openDays([Int])
}

/// A dungeon's identifier, its `rawValue` what a save stores. The Legacy Dungeons and the shared ones keep their names; a
/// place of the new dungeons is `place.` and its id in `scripts/dungeon-places/places.tsv`, so no two ever meet and
/// the « dungeon:species » keys of one catalog never read as the other's. A value no catalog knows fails to decode, as
/// the enum it replaces did.
struct DungeonID: RawRepresentable, Codable, Hashable, Sendable {
    let rawValue: String

    private init(unchecked rawValue: String) { self.rawValue = rawValue }

    init?(rawValue: String) {
        guard Self.known.contains(rawValue) else { return nil }
        self.rawValue = rawValue
    }

    init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        guard let id = DungeonID(rawValue: raw) else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "Unknown dungeon \(raw)"))
        }
        self = id
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }

    /// The new dungeons' place with this `places.tsv` id.
    init(place id: String) { self.init(unchecked: Self.placePrefix + id) }

    /// The Fusion Dungeon of this `FusionLab` id.
    init(fusionLab id: String) { self.init(unchecked: Self.fusionLabPrefix + id) }

    static let placePrefix = "place."
    static let fusionLabPrefix = "fusionLab."

    private static func legacyCase(_ name: String) -> DungeonID { DungeonID(unchecked: name) }

    /// The thirteen Legacy Dungeons (Q25, Q26: places of the series, their official names).
    static let viridianForest = legacyCase("viridianForest"), diglettsCave = legacyCase("diglettsCave"),
               mtMoon = legacyCase("mtMoon"), mtEmber = legacyCase("mtEmber"), victoryRoad = legacyCase("victoryRoad"),
               pokemonTower = legacyCase("pokemonTower"), dragonsDen = legacyCase("dragonsDen"),
               powerPlant = legacyCase("powerPlant"), seafoamIslands = legacyCase("seafoamIslands"),
               ceruleanCave = legacyCase("ceruleanCave"), mtCoronet = legacyCase("mtCoronet"),
               ruinsOfAlph = legacyCase("ruinsOfAlph"), hallOfOrigin = legacyCase("hallOfOrigin")
    /// The daily and weekly dungeons (2026-11-02): their boss is a battle form the player lacks, won if it falls, one
    /// try a day and one a week.
    static let daily = legacyCase("daily"), weekly = legacyCase("weekly")
    /// The villains' teams' hideouts (issue #180), one a team, of its tier (`VillainRules.hideout`): open while it
    /// keeps what it stole; they count for no tier, medal nor list.
    static let skullHideout = legacyCase("skullHideout"), magmaHideout = legacyCase("magmaHideout"),
               aquaHideout = legacyCase("aquaHideout"), galacticHideout = legacyCase("galacticHideout"),
               rocketHideout = legacyCase("rocketHideout"),
               plasmaHideout = legacyCase("plasmaHideout"), flareHideout = legacyCase("flareHideout"),
               aetherHideout = legacyCase("aetherHideout"), macroCosmosHideout = legacyCase("macroCosmosHideout"),
               starHideout = legacyCase("starHideout"), missFortunesHideout = legacyCase("missFortunesHideout")
    /// The fusion dungeon (Killian, 2026-12-09): the Cinnabar Lab, where Mewtwo was made. Its wild Pokémon and bosses
    /// are fusions; it counts for no tier, medal nor list, as the Ruins of Alph.
    static let cinnabarLab = legacyCase("cinnabarLab")

    static let legacyIDs: [DungeonID] = [.viridianForest, .diglettsCave, .mtMoon, .mtEmber, .victoryRoad, .pokemonTower,
                                         .dragonsDen, .powerPlant, .seafoamIslands, .ceruleanCave, .mtCoronet,
                                         .ruinsOfAlph, .hallOfOrigin]
    static let sharedIDs: [DungeonID] = [.daily, .weekly, .skullHideout, .magmaHideout, .aquaHideout, .galacticHideout,
                                         .rocketHideout, .plasmaHideout, .flareHideout, .aetherHideout,
                                         .macroCosmosHideout, .starHideout, .missFortunesHideout, .cinnabarLab]

    /// Every dungeon of every catalog: the Legacy Dungeons, the shared ones, then the new places and Fusion Dungeons.
    static let allCases: [DungeonID] = legacyIDs + sharedIDs + DungeonPlace.all.map { DungeonID(place: $0.id) }
        + FusionLab.all.map { DungeonID(fusionLab: $0.id) }
    private static let known = Set(allCases.map(\.rawValue))

    /// A place of the new dungeons.
    var isPlace: Bool { rawValue.hasPrefix(Self.placePrefix) }
    /// A Fusion Dungeon of the new catalog (`FusionLab`), not the Cinnabar Lab of the Legacy Dungeons.
    var isFusionLab: Bool { rawValue.hasPrefix(Self.fusionLabPrefix) }
    var isChallenge: Bool { self == .daily || self == .weekly }
    /// The Legacy Dungeons and the Cinnabar Lab, which left the shared ones (F6) though it stays out of `legacyIDs`' order.
    var isLegacy: Bool { Self.legacyIDs.contains(self) || self == .cinnabarLab }
    var isHideout: Bool { villain != nil }
    /// Its wild Pokémon and bosses are fusions of two of its species (`cinnabarLab`).
    var fusesItsPokemon: Bool { self == .cinnabarLab || isFusionLab }
    /// Outside the tiers: never counted to open the next tier, for a medal or in the dungeons' lists.
    var isOffTheTiers: Bool { self == .ruinsOfAlph || self == .cinnabarLab || isFusionLab || isChallenge || isHideout }

    /// The team whose hideout it is.
    var villain: VillainTeam? {
        switch self {
        case .skullHideout: .skull
        case .magmaHideout: .magma
        case .aquaHideout: .aqua
        case .galacticHideout: .galactic
        case .rocketHideout: .rocket
        case .plasmaHideout: .plasma
        case .flareHideout: .flare
        case .aetherHideout: .aether
        case .macroCosmosHideout: .macroCosmos
        case .starHideout: .star
        case .missFortunesHideout: .missFortunes
        default: nil
        }
    }
}

/// A dungeon's diorama: how it is drawn on the eggs' 64-pixel canvas and the moment it is frozen at.
struct DungeonScene: Sendable {
    let draw: @Sendable (Double, inout EggCanvas) -> Void
    let still: Double
}

/// One dungeon: its tier, team, rules, theme (always shown, R7), wild Pokémon, bosses (never shown, Q17), what opens
/// it, its secret bosses, its name and its scene. A place is declared here and nowhere else.
struct Dungeon: Sendable {
    let id: DungeonID
    let tier: DungeonTier
    let teamSize: Int
    let rules: [DungeonRule]
    /// The types of its wild Pokémon and of its boss, shown on its card.
    let themeTypes: [PokemonType]
    /// The species its wild Pokémon are drawn from.
    let wild: [Int]
    /// The bosses one is drawn from at the entry.
    var bosses: [Int]
    /// The form a boss is fought in, for a place whose boss is a regional form (Galarian Articuno).
    var bossForms: [Int: PokemonForm] = [:]
    /// A mixed place's Mid-Bosses, one of which waits halfway (Q60); empty elsewhere.
    var midBosses: [Int] = []
    let unlocks: [DungeonUnlock]
    var secrets: [ExpeditionBoss] = []
    /// The group a new dungeon's place is listed in; nil for the Legacy and the shared dungeons.
    var region: DungeonRegion? = nil
    /// A boss that comes out only once these species were beaten in the new dungeons (Q46).
    var conditions: [Int: [Int]] = [:]
    /// Q67: how much harder (or easier) a place's foes are than its tier's, `PlaceDifficulty`; 0 outside the new places.
    var foeStep = 0
    /// The Fusion Dungeon's fusions whose egg was won: the others come first.
    var fusionsWon: Set<FusionKey> = []
    let name: @Sendable (L) -> String
    let scene: DungeonScene

    /// Every exact fusion of two of its bosses, a Fusion Dungeon's.
    var bossFusions: [FusionKey] {
        guard id.isFusionLab else { return [] }
        return bosses.flatMap { head in bosses.filter { $0 != head }.map { FusionKey(head: head, body: $0) } }
    }

    /// The daily dungeon's eight floors and the weekly one's twelve, a hideout half its tier's (the owner, 2026-11-17:
    /// a quick strike to take back what was stolen, not a whole dungeon's price), else the tier's.
    var floors: Int {
        switch id {
        case .daily: 8
        case .weekly: 12
        default: id.isHideout ? (tier.floors + 1) / 2 : tier.floors
        }
    }

    /// Q2: the tier's cost; the daily dungeon 200M (the owner, 2026-11-02: friends spend 500M to 1.2B a day) and the
    /// weekly one a T4's, at today's difficulty, both scaled as every cost. Mt. Coronet, the hardest T4 (only
    /// legendaries, three bosses), is a third longer than a plain T4, 800M at today's difficulty (the owner, 2026-12-08).
    func cost(difficulty: Double) -> Int {
        switch id {
        case .daily: DungeonTier.t3.cost(difficulty: difficulty) * 2 / 3
        case .weekly: DungeonTier.t4.cost(difficulty: difficulty)
        case .mtCoronet: PokemonBalance.scaled(PokemonBalance.graduationTotal(.legendary) * 4 / 3, by: difficulty)
        // A hideout costs its floors' share of its tier's dungeon.
        default: id.isHideout ? tier.cost(difficulty: difficulty) * floors / tier.floors : tier.cost(difficulty: difficulty)
        }
    }
}

enum DungeonCatalog {
    /// The Legacy Dungeons, in the order the medals' steps, Mt. Coronet's door and the tiers' openings count them.
    static let legacy: [Dungeon] = DungeonID.legacyIDs.map(make)

    /// What both catalogs share, with the same identifiers: the challenges and the hideouts; the Cinnabar Lab is declared
    /// here but belongs to the Legacy Dungeons only (`DungeonID.isLegacy`).
    static let shared: [Dungeon] = DungeonID.sharedIDs.map(make)

    /// The new dungeons' places.
    static let places: [Dungeon] = DungeonPlace.all.map(make)

    /// The new dungeons' Fusion Dungeons.
    static let fusionLabs: [Dungeon] = FusionLab.all.map(\.dungeon)

    static let all: [Dungeon] = legacy + shared + places + fusionLabs

    private static let byID = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    static func dungeon(_ id: DungeonID) -> Dungeon { id.villain.map(VillainRules.hideout) ?? byID[id]! }

    private static func secret(_ species: Int, _ form: String? = nil) -> ExpeditionBoss {
        ExpeditionBoss(speciesID: species, form: form.map { PokemonForm($0) }, isShiny: false)
    }

    /// A name in the app's eight languages.
    static func named(_ ko: String, _ en: String, _ ja: String, _ es: String, _ fr: String, _ pt: String, _ de: String,
                      _ ru: String) -> @Sendable (L) -> String {
        { $0.t(ko, en, ja, es, fr, pt, de, ru) }
    }

    private static func make(_ id: DungeonID) -> Dungeon {
        switch id {
        case .viridianForest:
            return Dungeon(id: id, tier: .t1, teamSize: 3, rules: [.maxRarity(.common)], themeTypes: [.bug, .grass],
                           wild: themed([.bug, .grass], tier: .t1), bosses: [15, 12, 45], unlocks: [.graduated(6)],
                           secrets: [secret(251)],          // Celebi, the forests' guardian
                           name: named("상록숲", "Viridian Forest", "トキワのもり", "Bosque Verde", "Forêt de Jade",
                                 "Floresta de Viridian", "Vertania-Wald", "Виридиан-лес"),
                           scene: DungeonScene(draw: DungeonSprites.viridianForest, still: 0))
        case .diglettsCave:
            return Dungeon(id: id, tier: .t1, teamSize: 3, rules: [.noLegendary], themeTypes: [.ground, .rock],
                           wild: themed([.ground, .rock], tier: .t1), bosses: [51, 76, 208], unlocks: [.graduated(6)],
                           secrets: [secret(383)],            // Groudon, under the ground
                           name: named("디그다굴", "Diglett's Cave", "ディグダのあな", "Cueva Diglett", "Grotte Taupiqueur",
                                 "Caverna do Diglett", "Digda-Höhle", "Пещера Диглетта"),
                           scene: DungeonScene(draw: DungeonSprites.diglettsCave, still: 0.42))
        case .mtMoon:
            return Dungeon(id: id, tier: .t2, teamSize: 4, rules: [.oneRegion], themeTypes: [.fairy, .rock],
                           wild: themed([.fairy, .rock], tier: .t2) + FossilDig.lines.filter { SpeciesBattleTable.all[$0] != nil },
                           bosses: [36, 169, 139], unlocks: [.wonEvery(.t1)],
                           secrets: [secret(488)],                  // Cresselia, the moon's
                           name: named("달맞이산", "Mt. Moon", "おつきみやま", "Mt. Moon", "Mont Sélénite", "Monte Lua", "Mondberg",
                                 "Гора Луны"),
                           scene: DungeonScene(draw: DungeonSprites.mtMoon, still: 0))
        case .mtEmber:
            return Dungeon(id: id, tier: .t2, teamSize: 4, rules: [.bannedType(.water)], themeTypes: [.fire],
                           wild: themed([.fire], tier: .t2), bosses: [59, 467, 324], unlocks: [.wonEvery(.t1)],
                           secrets: [secret(146)],                 // Moltres, Mt. Ember (FireRed, LeafGreen)
                           name: named("불꽃산", "Mt. Ember", "ともしびやま", "Monte Ascuas", "Mont Braise", "Monte Brasa", "Glutberg",
                                 "Гора Эмбер"),
                           scene: DungeonScene(draw: DungeonSprites.mtEmber, still: 0.25))
        case .victoryRoad:
            return Dungeon(id: id, tier: .t3, teamSize: 6, rules: [.onlyStarters], themeTypes: [.grass, .fire, .water],
                           wild: finalStarters, bosses: [6, 3, 9], unlocks: [.wonEvery(.t2)],
                           secrets: [secret(639)],             // Terrakion, Unova's Victory Road
                           name: named("챔피언로드", "Victory Road", "チャンピオンロード", "Calle Victoria", "Route Victoire",
                                 "Estrada Vitória", "Siegesstraße", "Дорога победы"),
                           scene: DungeonScene(draw: DungeonSprites.victoryRoad, still: 0))
        case .pokemonTower:
            return Dungeon(id: id, tier: .t3, teamSize: 5, rules: [.maxRarity(.uncommon)], themeTypes: [.ghost],
                           wild: themed([.ghost], tier: .t3), bosses: [94, 442, 609], unlocks: [.wonEvery(.t2)],
                           secrets: [secret(802)],            // Marshadow, in the shadows
                           name: named("포켓몬타워", "Pokémon Tower", "ポケモンタワー", "Torre Pokémon", "Tour Pokémon",
                                 "Torre Pokémon", "Pokémon-Turm", "Покемон-башня"),
                           scene: DungeonScene(draw: DungeonSprites.pokemonTower, still: 0))
        case .dragonsDen:
            return Dungeon(id: id, tier: .t3, teamSize: 6, rules: [.atMostOneLegendary], themeTypes: [.dragon],
                           wild: themed([.dragon], tier: .t3), bosses: [149, 445, 635], unlocks: [.wonEvery(.t2)],
                           secrets: [secret(384)],              // Rayquaza, the dragon of the legends
                           name: named("용의굴", "Dragon's Den", "りゅうのあな", "Guarida Dragón", "Antre du Dragon",
                                 "Covil do Dragão", "Drachenhöhle", "Логово дракона"),
                           scene: DungeonScene(draw: DungeonSprites.dragonsDen, still: 0.2))
        case .powerPlant:
            return Dungeon(id: id, tier: .t3, teamSize: 5, rules: [.sharedType], themeTypes: [.electric, .steel],
                           wild: themed([.electric, .steel], tier: .t3), bosses: [462, 466, 101], unlocks: [.wonEvery(.t2)],
                           secrets: [secret(145)],              // Zapdos, the Power Plant
                           name: named("무인발전소", "Power Plant", "むじんはつでんしょ", "Central Energía", "Centrale",
                                 "Usina de Energia", "Kraftwerk", "Электростанция"),
                           scene: DungeonScene(draw: DungeonSprites.powerPlant, still: 0))
        case .seafoamIslands:
            return Dungeon(id: id, tier: .t4, teamSize: 6, rules: [.noLegendary, .maxRarity(.rare)],
                           themeTypes: [.ice, .water], wild: themed([.ice, .water], tier: .t4), bosses: [144, 249, 245],
                           unlocks: [.wonEvery(.t3)],
                           secrets: [secret(144, "galar")], // Galarian Articuno: Articuno is a boss there already
                           name: named("쌍둥이섬", "Seafoam Islands", "ふたごじま", "Islas Espuma", "Îles Écume",
                                 "Ilhas Seafoam", "Seeschauminseln", "Острова Сифоум"),
                           scene: DungeonScene(draw: DungeonSprites.seafoamIslands, still: 0))
        case .ceruleanCave:
            return Dungeon(id: id, tier: .t4, teamSize: 6, rules: [.noLegendary, .bannedType(.psychic)],
                           themeTypes: [.psychic], wild: themed([.psychic], tier: .t4), bosses: [150],
                           unlocks: [.wonEvery(.t3), .linesGraduated(100)],
                           secrets: [secret(151)],            // Mew, Mewtwo's origin
                           name: named("블루시티동굴", "Cerulean Cave", "ハナダのどうくつ", "Cueva Celeste", "Caverne Azurée",
                                 "Caverna Celeste", "Azuria-Höhle", "Церулинская пещера"),
                           scene: DungeonScene(draw: DungeonSprites.ceruleanCave, still: 0))
        case .mtCoronet:
            return Dungeon(id: id, tier: .t4, teamSize: 6, rules: [.onlyLegendaries],
                           themeTypes: [.steel, .water, .ghost, .dragon],
                           wild: themed([.steel, .water, .ghost, .dragon], tier: .t4), bosses: [483, 484, 487],
                           unlocks: [.wonEvery(.t3), .legendariesGraduated(10), .caughtBosses(bossDungeons(before: id))],
                           secrets: [secret(480), secret(481), secret(482)], // Uxie, Mesprit, Azelf, the lakes at its foot
                           name: named("천관산", "Mt. Coronet", "テンガンざん", "Monte Corona", "Mont Couronné", "Monte Coronet",
                                 "Kraterberg", "Гора Коронет"),
                           scene: DungeonScene(draw: DungeonSprites.mtCoronet, still: 0))
        case .cinnabarLab:
            // Its wild Pokémon are fusions of two of these, its bosses fusions of two legendaries (`Expedition`).
            return Dungeon(id: id, tier: .t4, teamSize: 6, rules: [], themeTypes: [.psychic],
                           wild: FusionCatalog.memberIDs.filter { SpeciesInfo.lineRarity(of: $0) != .legendary
                               && SpeciesInfo.all[$0]?.isLegendary != true && SpeciesBattleTable.all[$0] != nil }.sorted(),
                           // Arceus stays the Hall of Origin's alone.
                           bosses: FusionCatalog.memberIDs.filter { SpeciesInfo.lineRarity(of: $0) == .legendary
                               && SpeciesInfo.isFinal($0) && SpeciesBattleTable.all[$0] != nil && $0 != arceusID }.sorted(),
                           unlocks: [.fusionGraduated],
                           name: named("홍련섬 연구소", "Cinnabar Lab", "グレンじまのけんきゅうじょ", "Laboratorio de Isla Canela",
                                 "Labo de Cramois'Île", "Laboratório da Ilha Cinnabar", "Labor der Zinnoberinsel", "Лаборатория Синнабара"),
                           scene: DungeonScene(draw: DungeonSprites.cinnabarLab, still: 0))
        case .ruinsOfAlph:
            // Q25, Q13: secret, opened once by a Treasure Map; its rules are drawn at random (`alphRules`). Its boss
            // is a legendary or mythical final species but Arceus, one the player has not (the owner, 2026-11-25: any
            // final species made 600M and a map worth a Raichu): `CompanionStore.alphBossPool`, closed once empty.
            return Dungeon(id: id, tier: .t4, teamSize: 6, rules: [], themeTypes: [.psychic],
                           wild: [201] + themed([.psychic, .rock], tier: .t4),
                           bosses: SpeciesInfo.all.keys.filter { id in
                               id != arceusID && id <= 1025 && SpeciesInfo.isFinal(id) && SpeciesBattleTable.all[id] != nil
                                   && SpeciesInfo.lineRarity(of: id) == .legendary
                           }.sorted(),
                           unlocks: [.treasureMap, .legendaryLeft],
                           name: named("알프의 유적", "Ruins of Alph", "アルフのいせき", "Ruinas Alfa", "Ruines d'Alpha",
                                 "Ruínas de Alfa", "Alph-Ruinen", "Руины Альфа"),
                           scene: DungeonScene(draw: DungeonSprites.ruinsOfAlph, still: 0))
        case .hallOfOrigin:
            // A Mega or a Primal, a Gigantamax and four shinies (the owner, 2026-11-10; six shinies before). Its door is
            // Mt. Coronet's three bosses beaten, nothing more (the owner, 2026-11-10): that one waits for every boss before it.
            return Dungeon(id: id, tier: .t5, teamSize: 6,
                           rules: [.shinyOrBattleForm, .needsBattleForm([.mega, .primal]), .needsBattleForm([.gigantamax]),
                                   .atLeastShinies(4)],
                           themeTypes: [.normal],
                           wild: SpeciesInfo.all.keys.filter { id in
                               guard id <= 1025, let data = SpeciesBattleTable.all[id], let info = SpeciesInfo.all[id],
                                     !info.isLegendary, SpeciesInfo.isFinal(id) else { return false }
                               return data.baseStats.reduce(0, +) >= 530
                           }.sorted(),
                           bosses: [arceusID], unlocks: [.beatBosses([483, 484, 487])],
                           secrets: SecretBosses.trinity,
                           name: named("시작의 방", "Hall of Origin", "はじまりのま", "Sala del Origen", "Salle Originelle",
                                 "Salão da Origem", "Saal des Ursprungs", "Зал Истоков"),
                           scene: DungeonScene(draw: DungeonSprites.hallOfOrigin, still: 0))
        case .daily:
            // Hard on purpose (the owner): a T4's foes, the strongest finals, a Mega at the end (`challengeBoss`).
            return Dungeon(id: id, tier: .t4, teamSize: 6, rules: [], themeTypes: [], wild: strongFinals(530),
                           bosses: [], unlocks: [.wonTier(.t3)],
                           name: named("오늘의 던전", "Daily dungeon", "今日のダンジョン", "Mazmorra del día", "Donjon du jour", "Masmorra do dia",
                                 "Tages-Dungeon", "Подземелье дня"),
                           scene: DungeonScene(draw: DungeonSprites.mtCoronet, still: 0))
        case .weekly:
            return Dungeon(id: id, tier: .t5, teamSize: 6, rules: [], themeTypes: [], wild: strongFinals(560),
                           bosses: [], unlocks: [.wonTier(.t4)],
                           name: named("이번 주 던전", "Weekly dungeon", "今週のダンジョン", "Mazmorra de la semana", "Donjon de la semaine",
                                 "Masmorra da semana", "Wochen-Dungeon", "Подземелье недели"),
                           scene: DungeonScene(draw: DungeonSprites.hallOfOrigin, still: 0))
        default:
            return VillainRules.hideout(id.villain ?? .rocket)
        }
    }

    private static func make(_ place: DungeonPlace) -> Dungeon {
        let id = DungeonID(place: place.id)
        var bosses: [Int] = [], forms: [Int: PokemonForm] = [:]
        for key in place.bosses {
            let (species, form) = speciesAndForm(of: key)
            bosses.append(species)
            if let form { forms[species] = form }
        }
        var midBosses: [Int] = []
        for key in place.midBosses {
            let (species, form) = speciesAndForm(of: key)
            midBosses.append(species)
            if let form { forms[species] = form }
        }
        let secrets = place.secretBosses.map { key -> ExpeditionBoss in
            let (species, form) = speciesAndForm(of: key)
            return ExpeditionBoss(speciesID: species, form: form, isShiny: false)
        }
        let wild = PlaceWilds.wild(placeID: place.id, tier: place.tier, bosses: place.bosses)
        return Dungeon(id: id, tier: place.tier, teamSize: [3, 4, 5, 6, 6][place.tier.rawValue - 1], rules: PlaceRules.rules(of: place.id),
                       themeTypes: types(of: place, wild: wild), wild: wild, bosses: bosses, bossForms: forms,
                       midBosses: midBosses, unlocks: ladderUnlock(of: place) + (PlaceOpenDays.weekdays[place.id].map { [.openDays($0)] } ?? []), secrets: secrets, region: place.region,
                       conditions: Dictionary(uniqueKeysWithValues: place.conditions.map { (species(of: $0.key), $0.value.map(species)) }),
                       foeStep: PlaceDifficulty.step(of: place.id),
                       name: place.name, scene: place.scene)
    }

    /// Q48: the first tier a region has opens with six graduates, each later one when every place of the previous tier the
    /// region has is won, a place with open days aside (Q82). A hidden place is off the ladder and opens with a Treasure Map (Q52).
    private static func ladderUnlock(of place: DungeonPlace) -> [DungeonUnlock] {
        guard !place.isHidden else { return [.graduated(6), .treasureMap] }
        let below = DungeonPlace.all.filter { $0.region == place.region && $0.isOnLadder && $0.tier < place.tier }.map(\.tier).max()
        return [below.map { .wonRegionTier(place.region, $0) } ?? .graduated(6)]
    }

    private static func speciesAndForm(of key: Int) -> (Int, PokemonForm?) {
        let species = SpeciesBattleTable.all[key]?.speciesID ?? key
        guard species != key else { return (species, nil) }
        return (species, PokemonForm.entries(speciesID: species).first { $0.pokemonID == key }?.form)
    }

    private static func species(of key: Int) -> Int { SpeciesBattleTable.all[key]?.speciesID ?? key }

    /// The types a place's card shows, three at most: its bosses' (the mid-way ones included), then those most of its wild
    /// Pokémon have.
    private static func types(of place: DungeonPlace, wild: [Int]) -> [PokemonType] {
        var types: [PokemonType] = []
        for key in place.bosses + place.midBosses {
            for type in SpeciesBattleTable.all[key]?.types ?? [] where !types.contains(type) { types.append(type) }
        }
        var counts: [PokemonType: Int] = [:]
        for species in wild { for type in SpeciesBattleTable.all[species]?.types ?? [] { counts[type, default: 0] += 1 } }
        let byCount = counts.keys.sorted { (counts[$0]!, $1.rawValue) > (counts[$1]!, $0.rawValue) }
        return Array((types + byCount.filter { !types.contains($0) }).prefix(3))
    }

    /// What the new dungeons' list shows under a region: its hideouts, then its places by tier.
    @MainActor
    static func listed(in region: DungeonRegion, store: CompanionStore) -> [DungeonID] {
        let labs = FusionLab.all.filter { $0.region == region }.map { DungeonID(fusionLab: $0.id) }
        return placesByRegion[region, default: []].filter(store.isListed) + labs.filter(store.isListed)
    }

    /// What a region's header counts: the places it lists and those won.
    @MainActor
    static func progress(in region: DungeonRegion, store: CompanionStore) -> (won: Int, listed: Int) {
        let places = listed(in: region, store: store)
        return (places.filter { store.dungeonProgress.wins($0) > 0 }.count, places.count)
    }

    private static let placesByRegion: [DungeonRegion: [DungeonID]] = Dictionary(
        grouping: places.enumerated().sorted { ($0.element.tier, $0.offset) < ($1.element.tier, $1.offset) }.map(\.element),
        by: { $0.region! }).mapValues { $0.map(\.id) }

    /// The Ruins of Alph's boss drawn from `pool`, the legendaries and mythicals the player has not: one time in
    /// `SecretBosses.odds` its shiny, the Ruins' secret (the owner, 2026-11-25). Nil once the pool is empty.
    static func alphBoss(from pool: [Int], seed: UInt64) -> ExpeditionBoss? {
        guard !pool.isEmpty else { return nil }
        var random = BattleRandom(seed: seed ^ 0xA1F_B055)
        let species = pool[random.below(pool.count)]
        return ExpeditionBoss(speciesID: species, form: nil, isShiny: random.below(SecretBosses.odds) == 0)
    }

    /// The dungeons listed before this one whose bosses are set: the Ruins of Alph (any species), the challenges and
    /// the hideouts aside.
    static func bossDungeons(before id: DungeonID) -> [DungeonID] {
        DungeonID.legacyIDs.prefix { $0 != id }.filter { !$0.isOffTheTiers }
    }

    /// These dungeons' bosses, each species once, in their order.
    static func bosses(of ids: [DungeonID]) -> [Int] {
        var seen = Set<Int>()
        return ids.flatMap { dungeon($0).bosses }.filter { seen.insert($0).inserted }
    }

    /// Final species, never legendary, of at least this base stat total: the challenges' wild Pokémon.
    static func strongFinals(_ total: Int) -> [Int] {
        SpeciesInfo.all.keys.filter { id in
            guard id <= 1025, let data = SpeciesBattleTable.all[id], let info = SpeciesInfo.all[id], !info.isLegendary,
                  SpeciesInfo.isFinal(id) else { return false }
            return data.baseStats.reduce(0, +) >= total
        }.sorted()
    }

    static let arceusID = 493

    /// The final stages of the nine regions' starters, Victory Road's wild Pokémon.
    static let finalStarters = [3, 6, 9, 154, 157, 160, 254, 257, 260, 389, 392, 395, 497, 500, 503, 655, 658,
                                652, 724, 727, 730, 812, 815, 818, 908, 911, 914].sorted()

    /// Wild Pokémon of these types, never legendary: any stage in T1 and T2, only final stages from T3.
    static func themed(_ types: [PokemonType], tier: DungeonTier) -> [Int] {
        SpeciesInfo.all.keys.filter { id in
            guard id <= 1025, let data = SpeciesBattleTable.all[id], let info = SpeciesInfo.all[id], !info.isLegendary,
                  data.types.contains(where: types.contains) else { return false }
            switch tier {
            case .t1: return SpeciesInfo.lineRarity(of: id) != .rare
            case .t2: return true
            default: return SpeciesInfo.isFinal(id)
            }
        }.sorted()
    }

    /// The Ruins of Alph's rules, drawn from a visit's seed: a team of three to six and one or two rules.
    static func alphRules(seed: UInt64) -> (teamSize: Int, rules: [DungeonRule]) {
        var random = BattleRandom(seed: seed)
        let size = 3 + random.below(4)
        let pool: [DungeonRule] = [.noLegendary, .maxRarity(.uncommon), .maxRarity(.rare), .oneRegion, .sharedType,
                                   .bannedType(PokemonType.allCases[random.below(PokemonType.allCases.count)])]
        var rules = [pool[random.below(pool.count)]]
        if random.chance(50) {
            let second = pool[random.below(pool.count)]
            if second != rules[0] { rules.append(second) }
        }
        return (size, rules)
    }
}
