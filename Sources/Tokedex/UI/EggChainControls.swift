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

/// Under an egg of the Bag while candies are given at each hatch: puts it aside to incubate after the egg under way
/// (Killian, 2026-12-29), or takes it back. It sends no Pokémon off, so it asks no confirmation.
@MainActor
struct NextEggControls: View {
    let store: CompanionStore
    let egg: NextEgg

    var body: some View {
        let l = store.l
        let isAside = store.state.nextEggs.contains(egg)
        HStack(spacing: 8) {
            if isAside {
                let place = store.nextEggPlace(egg)
                Label(place.map(l.nextEggQueued) ?? l.eggChainPaused, systemImage: place == nil ? "pause.circle" : "clock")
                    .font(.caption2.weight(.semibold)).foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(store.state.nextEggs.contains(where: store.canHatchNext) ? l.nextEggHintInLine : l.nextEggHint(raising: store.hasActive))
                    .font(.caption2).foregroundStyle(.tertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 4)
            Button(isAside ? l.cancel : l.nextEggStart) { store.toggleNextEgg(egg) }
                .buttonStyle(.pill())
                .fixedSize()
        }
    }
}
