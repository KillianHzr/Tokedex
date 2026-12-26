import Foundation

/// The Mid-Boss of a mixed place, drawn at the entry among its notables and fought on the middle floor (Q60).
struct MidBossEncounter: Codable, Sendable, Equatable {
    var boss: ExpeditionBoss
    /// What its capture gives, settled at the departure like the final boss's (`CompanionStore.bossReward`).
    var reward: Expedition.BossReward?
    /// Fought and won: a defeat ends the expedition, so a Mid-Boss that was fought and not beaten never comes back.
    var beaten = false
    var capturing = false
    var caught = false
}

extension Expedition {
    /// Whether the Mid-Boss still waits on the way.
    var midBossAhead: Bool { midBoss.map { !$0.beaten } ?? false }

    /// The one the throws go to: the Mid-Boss's, the Origin trio's after Arceus, else the boss's.
    var captureTarget: ExpeditionBoss {
        if midBoss?.capturing == true, let midBoss { return midBoss.boss }
        return secret?.capturing == true ? (secret?.boss ?? boss) : boss
    }
}

extension ExpeditionEngine {
    /// The middle floor: 6th of 12, 8th of 15.
    static func midBossFloor(floors: Int) -> Int { (floors + 1) / 2 }

    static func drawMidBoss(dungeon: Dungeon, seed: UInt64, shinyDenominator: Int) -> MidBossEncounter? {
        guard !dungeon.midBosses.isEmpty else { return nil }
        var random = BattleRandom(seed: seed ^ 0x31D_B055)
        let species = dungeon.midBosses[random.below(dungeon.midBosses.count)]
        let isShiny = random.below(max(1, shinyDenominator)) == 0
        return MidBossEncounter(boss: ExpeditionBoss(speciesID: species, form: dungeon.bossForms[species], isShiny: isShiny))
    }

    static func isAtMidBoss(_ e: Expedition) -> Bool {
        e.midBossAhead && e.floor == midBossFloor(floors: e.floors) && e.floor < e.floors
    }

    static func fightMidBoss(_ e: inout Expedition, dungeon: Dungeon, random: inout BattleRandom, context: ExpeditionContext) {
        guard let mid = e.midBoss else { return }
        append(&e, .bossReached(speciesID: mid.boss.speciesID, isShiny: mid.boss.isShiny, form: mid.boss.form, secret: nil),
               rare: true, context: context)
        let alive = e.team.filter { !$0.isFainted }
        guard let spec = bossSpec(mid.boss, tier: dungeon.tier, step: dungeon.foeStep, random: &random), !alive.isEmpty else {
            finish(&e, won: false, context: context)
            return
        }
        let setup = BattleSetup(sides: [BattleSideSpec(battlers: alive.map(\.spec), active: 1, berries: e.usableBerries),
                                        BattleSideSpec(battlers: [spec], active: 1)], seed: random.next())
        let outcome = BattleEngine.run(setup)
        for i in e.team.indices {
            if let hp = outcome.hpLeft[e.team[i].spec.id] { e.team[i].spec.hp = hp }
        }
        e.settleBerries(left: outcome.berriesLeft.first ?? e.usableBerries)
        e.battles += 1
        let won = outcome.winner == 0
        append(&e, .battle(ExpeditionBattle(kind: .boss, setup: setup, won: won, duration: outcome.duration,
                                            foes: [spec.speciesID])), rare: won, context: context)
        guard won else {
            finish(&e, won: false, context: context)
            return
        }
        e.midBoss?.beaten = true
        if mid.reward == .lootOnly {
            offerHealIfCritical(&e)
        } else {
            e.midBoss?.capturing = true
            e.phase = .capture(throwsLeft: captureThrows)
        }
    }

    /// Its throws over, the expedition walks on to the next floor.
    static func endMidBossCapture(_ e: inout Expedition) {
        guard e.midBoss?.capturing == true else { return }
        e.midBoss?.capturing = false
        e.phase = .exploring
        e.floor += 1
        offerHealIfCritical(&e)
    }

    static func throwAtMidBoss(_ e: inout Expedition, ball: ItemKind?, context: ExpeditionContext) -> Bool {
        guard case .capture(let left) = e.phase, left > 0, let mid = e.midBoss else { return false }
        var random = BattleRandom(seed: e.seed &+ 0x31D_C0FE &+ UInt64(left))
        let odds = throwOdds(mid.boss, ball: ball)
        let caught = Double(random.below(1000)) / 1000 < odds
        e.note(.bossThrow, odds: perMilleOdds(odds), hit: caught)
        append(&e, .capture(attempt: 4 - left, ball: ball?.rawValue, caught: caught), rare: caught, context: context)
        if caught {
            if let egg = eggInPlace(mid.reward, tier: context.tier) {
                e.loot.add(egg)
            } else {
                e.loot.eggs.append(DungeonEgg(id: "mid-\(e.seed)", baseID: SpeciesInfo.baseID(of: mid.boss.speciesID),
                                              form: mid.boss.form, isShiny: mid.boss.isShiny,
                                              sourceSpeciesID: mid.boss.speciesID))
            }
            e.midBoss?.caught = true
            endMidBossCapture(&e)
        } else if left > 1 {
            e.phase = .capture(throwsLeft: left - 1)
        } else {
            endMidBossCapture(&e)
        }
        return caught
    }
}
