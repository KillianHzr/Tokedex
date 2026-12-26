import Foundation

extension FusionLab {
    static let shownFusions = 16

    var possibleFusions: Int { dungeon.wild.count * dungeon.wild.count }

    private var starters: ClosedRange<Int>? {
        switch region {
        case .kanto: 1...9
        case .johto: 152...160
        case .hoenn: 252...260
        case .sinnoh: 387...395
        default: nil
        }
    }

    /// Always the same for a dungeon (F24): its region's starters, or its wild Pokémon where Infinite Fusion has none.
    var firstFusions: [FusionKey] {
        let wild = dungeon.wild
        let pool = wild.filter { starters?.contains($0) == true }
        var seed: UInt64 = 0xCBF2_9CE4_8422_2325
        for byte in id.utf8 { seed = (seed ^ UInt64(byte)) &* 0x100_0000_01B3 }
        return Self.fusions(of: pool.count > 1 ? pool : wild, seed: seed, distinct: true)
    }

    func otherFusions(seed: UInt64) -> [FusionKey] { Self.fusions(of: dungeon.wild, seed: seed, distinct: false) }

    private static func fusions(of pool: [Int], seed: UInt64, distinct: Bool) -> [FusionKey] {
        var random = BattleRandom(seed: seed)
        var drawn: [FusionKey] = []
        while drawn.count < min(shownFusions, pool.count * (distinct ? pool.count - 1 : pool.count)) {
            let key = ExpeditionEngine.fusionOfWild(head: pool[random.below(pool.count)], in: pool, random: &random)
            if !drawn.contains(key), !distinct || key.head != key.body { drawn.append(key) }
        }
        return drawn
    }
}
