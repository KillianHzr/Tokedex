import Foundation

extension ExpeditionEngine {
    /// A Fusion Dungeon's Pokémon: `head` fused with one of the dungeon's wild ones, itself included.
    static func fusionOfWild(head: Int, in wild: [Int], random: inout BattleRandom) -> FusionKey {
        FusionKey(head: head, body: wild[random.below(wild.count)])
    }
}
