import Foundation

/// A dungeon explored several times in a row by the same team (Killian, 2026-12-30: "dire combien de fois en boucle le
/// donjon doit être enchainé et on doit pouvoir l'arrêter avant"), and what it brought back. Each return hides the one
/// before: the loot is added up here, and stays once over until the player has read it.
struct DungeonChain: Codable, Sendable, Equatable {
    static let maxCount = 99

    let dungeon: DungeonID
    let team: [String]
    var keepsMasterBall = false
    /// How many expeditions the player asked for.
    var total: Int
    var done = 0
    var won = 0
    var tokens = 0
    var loot = ExpeditionLoot()
    /// The moves its Technical Capsules unlocked.
    var moves: [String] = []
    /// The dungeons its victories opened: the return that told it is hidden by the next departure.
    var unlocked: [DungeonID] = []
    /// Stopped by the player: the expedition under way is its last.
    var isStopping = false
    var isOver = false
    /// A defeat ended it (Killian, 2026-12-30: "ça doit arrêter la boucle si on perd un donjon").
    var isLost = false

    /// The expedition under way, from 1.
    var current: Int { min(done + 1, total) }
    /// The expedition under way is the last, stopped or not.
    var isLast: Bool { isStopping || current >= total }
    /// How many things its loot holds.
    var lootCount: Int { loot.candies + loot.items.values.reduce(0) { $0 + max(0, $1) } + loot.eggs.count }
}

extension DungeonChain {
    /// A field a later build adds, or one damaged, costs only itself: the chain under way goes on after an update.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(dungeon: try c.decode(DungeonID.self, forKey: .dungeon), team: try c.decode([String].self, forKey: .team),
                  keepsMasterBall: c.lenient(Bool.self, forKey: .keepsMasterBall, default: false),
                  total: try c.decode(Int.self, forKey: .total), done: c.lenient(Int.self, forKey: .done, default: 0),
                  won: c.lenient(Int.self, forKey: .won, default: 0), tokens: c.lenient(Int.self, forKey: .tokens, default: 0),
                  loot: c.lenient(ExpeditionLoot.self, forKey: .loot, default: ExpeditionLoot()),
                  moves: c.lenient([String].self, forKey: .moves, default: []),
                  unlocked: c.lenient([Lossy<DungeonID>].self, forKey: .unlocked, default: []).compactMap(\.value),
                  isStopping: c.lenient(Bool.self, forKey: .isStopping, default: false),
                  isOver: c.lenient(Bool.self, forKey: .isOver, default: false),
                  isLost: c.lenient(Bool.self, forKey: .isLost, default: false))
    }
}

extension CompanionStore {
    var dungeonChain: DungeonChain? { state.dungeons.chain }

    /// The chain whose expedition is under way.
    var runningDungeonChain: DungeonChain? {
        dungeonChain.flatMap { !$0.isOver && expedition?.dungeon == $0.dungeon ? $0 : nil }
    }

    /// The chain that ended, its loot not read yet.
    var endedDungeonChain: DungeonChain? { dungeonChain.flatMap { $0.isOver ? $0 : nil } }

    /// How many times in a row this dungeon can be explored: 1 where a chain makes no sense, a challenge (one try a day),
    /// a hideout (closed once won) and the Ruins of Alph (other rules each time); as many as the Bag has keys and maps
    /// where they are spent each time.
    func maxDungeonChain(_ id: DungeonID) -> Int {
        guard !id.isChallenge, !id.isHideout, id != .ruinsOfAlph else { return 1 }
        let paid = [(ItemKind.legendaryKey, keysToEnter(id)), (.treasureMap, mapsToEnter(id))]
            .filter { $0.1 > 0 }.map { itemCount($0.0) / $0.1 }
        return min(DungeonChain.maxCount, max(1, paid.min() ?? DungeonChain.maxCount))
    }

    /// Sets the team off `times` in a row, as `startExpedition` does once.
    @discardableResult
    func startDungeonChain(_ id: DungeonID, team: [String], times: Int, keepsMasterBall: Bool = false) -> Bool {
        let times = min(max(1, times), maxDungeonChain(id))
        guard startExpedition(id, team: team, keepsMasterBall: keepsMasterBall) else { return false }
        guard times > 1 else { return true }
        changeDungeons { $0.chain = DungeonChain(dungeon: id, team: team, keepsMasterBall: keepsMasterBall, total: times) }
        AppLog.write("dungeon chain: \(id.rawValue) x\(times)")
        persist()
        return true
    }

    /// Stops the chain after the expedition under way, which goes on, or takes that back.
    func setDungeonChainStopping(_ stopping: Bool) {
        guard runningDungeonChain != nil else { return }
        changeDungeons { $0.chain?.isStopping = stopping }
        AppLog.write("dungeon chain: \(stopping ? "stops after this one" : "goes on")")
        persist()
    }

    /// The ended chain was read.
    func markDungeonChainRead() {
        guard endedDungeonChain != nil else { return }
        changeDungeons { $0.chain = nil }
        persist()
    }

    /// An expedition of the chain ended: its loot is added, and the team sets off again, unless it lost, it was the
    /// last, the player left it, or the team can no longer go (a key stolen, a member sent off).
    func followDungeonChain(_ dungeon: DungeonID, won: Bool, leftEarly: Bool, tokens: Int, loot: ExpeditionLoot, move: String?,
                            unlocked: [DungeonID]) {
        guard var chain = dungeonChain, !chain.isOver, chain.dungeon == dungeon else { return }
        let goesOn = won && !chain.isLast
        chain.isLost = !won && !leftEarly
        chain.done += 1
        if won { chain.won += 1 }
        chain.tokens += tokens
        chain.loot.add(loot)
        if let move { chain.moves.append(move) }
        chain.unlocked += unlocked
        changeDungeons { $0.chain = chain }
        if goesOn, startExpedition(dungeon, team: chain.team, keepsMasterBall: chain.keepsMasterBall) { return }
        // After a single expedition, its own result tells everything.
        changeDungeons { $0.chain?.isOver = true; if chain.done < 2 { $0.chain = nil } }
        AppLog.write("dungeon chain: over, \(chain.done) of \(chain.total), \(chain.won) won")
        persist()
    }

    /// The emergency heal waits for the player, who set a chain off to be away: the team goes on without it, the wallet
    /// never spent by itself.
    func passTheHealInADungeonChain() {
        guard runningDungeonChain != nil, case .awaitingHeal? = expedition?.phase else { return }
        answerEmergencyHeal(pay: false)
    }
}
