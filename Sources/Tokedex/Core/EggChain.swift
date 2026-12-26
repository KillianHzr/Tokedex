import Foundation

/// The Bag's eggs used one after another (Killian, 2026-12-26): each graduation incubates one more of them until none is
/// left (`CompanionStore.setEggChain`). A counted egg by its item, the Costume Eggs by their month, as the Bag stacks them.
enum EggChain: Codable, Equatable, Sendable {
    case item(ItemKind)
    case costume(month: Int)
}
