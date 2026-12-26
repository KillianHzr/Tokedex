import SwiftUI

/// Under a stack of eggs of the Bag: chains them, one at each graduation until the last (Killian, 2026-12-26), or stops
/// the chain under way. It sends no Pokémon off, so it asks no confirmation.
@MainActor
struct EggChainControls: View {
    let store: CompanionStore
    let chain: EggChain

    var body: some View {
        let l = store.l
        let isOn = store.state.eggChain == chain
        if isOn || store.canChainEggs(chain) {
            HStack(spacing: 8) {
                if isOn {
                    // Nothing to take now (the graduation gives the same egg, or the Costume Eggs are locked): said.
                    let comes = store.hasChainEgg(chain)
                    Label(comes ? l.eggChainOn : l.eggChainPaused, systemImage: comes ? "repeat" : "pause.circle")
                        .font(.caption2.weight(.semibold)).foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(l.eggChainHint).font(.caption2).foregroundStyle(.tertiary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                Button(isOn ? l.eggChainStop : l.eggChainStart) { store.setEggChain(isOn ? nil : chain) }
                    .buttonStyle(.pill())
                    .fixedSize()
            }
        }
    }
}
