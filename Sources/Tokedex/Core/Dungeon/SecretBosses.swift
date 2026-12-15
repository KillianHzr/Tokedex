import Foundation

/// A secret boss met in an expedition (the owner, 2026-11-10): a legendary or mythical of the dungeon's place in the
/// games, one time in a hundred. In T1 to T4 it takes the boss's place; in the Hall of Origin it comes after Arceus,
/// never in his place, three at once (`after`). Kept apart from the dungeon's bosses: it counts for none of their
/// records (Mt. Coronet's door, the medals), Galarian Articuno beaten is not Articuno beaten.
struct SecretEncounter: Codable, Sendable, Equatable {
    /// The one its capture gives.
    var boss: ExpeditionBoss
    /// Its team when it fights with others: the Origin trio.
    var foes: [ExpeditionBoss]?
    /// After the dungeon's own boss rather than in its place (the Hall of Origin).
    var after: Bool
    /// Caught once already: beaten for its loot only, no throw.
    var lootOnly: Bool
    /// The fight after the boss was played (whatever its end); its throws under way; caught.
    var fought: Bool?
    var capturing: Bool?
    var caught: Bool?
}

enum SecretBosses {
    /// One expedition in a hundred.
    static let odds = 100

    /// Each dungeon's secret (validated by the owner, 2026-11-10): from his list of the games' places when it names one,
    /// else the closest in spirit. Mt. Coronet's is one of the lake trio, the Hall of Origin's the Origin trio.
    static func candidates(_ id: DungeonID) -> [ExpeditionBoss] {
        func one(_ species: Int, _ form: String? = nil) -> ExpeditionBoss {
            ExpeditionBoss(speciesID: species, form: form.map { PokemonForm($0) }, isShiny: false)
        }
        switch id {
        case .viridianForest: return [one(251)]          // Celebi, the forests' guardian
        case .diglettsCave: return [one(383)]            // Groudon, under the ground
        case .mtMoon: return [one(488)]                  // Cresselia, the moon's
        case .mtEmber: return [one(146)]                 // Moltres, Mt. Ember (FireRed, LeafGreen)
        case .victoryRoad: return [one(639)]             // Terrakion, Unova's Victory Road
        case .pokemonTower: return [one(802)]            // Marshadow, in the shadows
        case .dragonsDen: return [one(384)]              // Rayquaza, the dragon of the legends
        case .powerPlant: return [one(145)]              // Zapdos, the Power Plant
        case .seafoamIslands: return [one(144, "galar")] // Galarian Articuno: Articuno is a boss there already
        case .ceruleanCave: return [one(151)]            // Mew, Mewtwo's origin
        case .mtCoronet: return [one(480), one(481), one(482)] // Uxie, Mesprit, Azelf, the lakes at its foot
        // Its boss shiny instead, one time in a hundred (`DungeonCatalog.alphBoss`, the owner, 2026-11-25): Regigigas,
        // its secret before, is one of its bosses now.
        case .ruinsOfAlph: return []
        // Its bosses are fusions already.
        case .cinnabarLab: return []
        case .hallOfOrigin: return trinity
        case .daily, .weekly, .skullHideout, .magmaHideout, .aquaHideout, .galacticHideout, .rocketHideout: return []
        }
    }

    /// Dialga, Palkia and Giratina in their Origin Forme, together in the Hall of Origin.
    static let trinity = [ExpeditionBoss(speciesID: 483, form: PokemonForm("origin"), isShiny: false),
                          ExpeditionBoss(speciesID: 484, form: PokemonForm("origin"), isShiny: false),
                          ExpeditionBoss(speciesID: 487, form: PokemonForm("origin"), isShiny: false)]

    /// The record a secret is kept under in its dungeon: "seafoamIslands:144:galar".
    static func key(_ dungeon: DungeonID, _ boss: ExpeditionBoss) -> String {
        "\(dungeon.rawValue):\(boss.speciesID)" + (boss.form.map { ":\($0.rawValue)" } ?? "")
    }

    /// The dungeon's secrets not caught yet: while one is left, each expedition draws its one in `odds`.
    static func left(_ id: DungeonID, caught: Set<String>) -> [ExpeditionBoss] {
        candidates(id).filter { !caught.contains(key(id, $0)) }
    }

    /// The dungeon's secrets never met nor caught: those the one in `odds` roll draws from. A secret met and not caught
    /// is in the pool (`inPool`) instead.
    static func unmet(_ id: DungeonID, met: Set<String>, caught: Set<String>) -> [ExpeditionBoss] {
        left(id, caught: caught).filter { !met.contains(key(id, $0)) }
    }

    /// The dungeon's secrets met and not caught: they joined its boss pool (the owner, 2026-12-14: "when we came across a
    /// secret boss, if we don't catch it, it must enter the dungeon's official pool and have as much chance to appear
    /// as the other bosses"). Caught, one leaves it for good.
    static func inPool(_ id: DungeonID, met: Set<String>, caught: Set<String>) -> [ExpeditionBoss] {
        left(id, caught: caught).filter { met.contains(key(id, $0)) }
    }

    /// The expedition's secret from the boss pool (the owner, 2026-12-14): `regularBosses` bosses of the dungeon and the
    /// secrets in its pool are each drawn 1/(n+m), the Hall of Origin's trio being one entry (it follows Arceus, who
    /// is never replaced). Nil when a regular boss is drawn, and always when the pool is empty. Its own salt keeps the
    /// regular boss and the one in `odds` roll as they were.
    static func poolDraw(_ id: DungeonID, seed: UInt64, regularBosses n: Int, met: Set<String>, caught: Set<String>,
                         owned: (ExpeditionBoss) -> Bool) -> SecretEncounter? {
        let pool = inPool(id, met: met, caught: caught)
        guard !pool.isEmpty else { return nil }
        var random = BattleRandom(seed: seed ^ 0x9001_5EC2_E7B0)
        let entries = id == .hallOfOrigin ? 1 : pool.count
        let drawn = random.below(max(0, n) + entries)
        guard drawn >= max(0, n) else { return nil }
        let boss = pool[id == .hallOfOrigin ? random.below(pool.count) : drawn - max(0, n)]
        return encounter(id, boss, owned: owned)
    }

    /// The expedition's secret, drawn from its seed: one in `odds`, among those never met nor caught (`unmet`; a secret
    /// in the pool comes by `poolDraw`). A secret caught never comes back (the owner, 2026-11-10: it would take a run
    /// from the bosses Mt. Coronet waits for); a dungeon whose secrets are all caught has none left. `owned` makes its
    /// egg shiny ("si on les a déjà ça nous donne l'oeuf en shiny").
    static func draw(_ id: DungeonID, seed: UInt64, caught: Set<String>, met: Set<String> = [],
                     owned: (ExpeditionBoss) -> Bool) -> SecretEncounter? {
        let left = unmet(id, met: met, caught: caught)
        guard !left.isEmpty else { return nil }
        var random = BattleRandom(seed: seed ^ 0x5EC2_E7B0_0D05)
        guard random.below(odds) == 0 else { return nil }
        return encounter(id, left[random.below(left.count)], owned: owned)
    }

    private static func encounter(_ id: DungeonID, _ chosen: ExpeditionBoss, owned: (ExpeditionBoss) -> Bool) -> SecretEncounter {
        var boss = chosen
        boss.isShiny = owned(boss)
        return SecretEncounter(boss: boss, foes: id == .hallOfOrigin ? trinity : nil, after: id == .hallOfOrigin,
                               lootOnly: false)
    }
}
