import SwiftUI

/// Under a stack of candies of the Bag: gives them to each Pokémon as it hatches (Killian, 2026-12-29), or stops it.
/// Nothing goes to the Pokémon raised now, so it asks no confirmation.
@MainActor
struct CandyChainControls: View {
    let store: CompanionStore
    let kind: ItemKind

    var body: some View {
        let l = store.l
        let isOn = store.isCandyChained(kind)
        if isOn || store.canChainCandies(kind) {
            HStack(spacing: 8) {
                if isOn {
                    let used = store.nextHatchTakes(kind)
                    Label(used ? l.candyChainOn : l.candyChainPaused(kind), systemImage: used ? "repeat" : "pause.circle")
                        .font(.caption2.weight(.semibold)).foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(l.candyChainHint).font(.caption2).foregroundStyle(.tertiary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                Button(isOn ? l.eggChainStop : l.candyChainStart) { store.setCandyChain(kind, on: !isOn) }
                    .buttonStyle(.pill())
                    .fixedSize()
            }
        }
    }
}

/// Over every screen of the app while candies are given at each hatch: how many are left, and the button that stops it
/// at once (Killian, 2026-12-29: "pour qu'on puisse désactiver vite et facilement et qu'on l'oublie pas").
@MainActor
struct CandyChainBanner: View {
    let store: CompanionStore

    var body: some View {
        let l = store.l
        let kinds = store.chainedCandies
        if !kinds.isEmpty {
            HStack(spacing: 8) {
                // Two chains: one of them serves whatever hatches.
                let paused = kinds.count == 1 && !store.nextHatchTakes(kinds[0])
                Image(systemName: paused ? "pause.circle" : "repeat").font(.callout.weight(.bold)).foregroundStyle(Color.readableOrange)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 1) {
                    Text(l.candyChainBannerTitle).font(.caption.weight(.semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    if kinds.count == 1 {   // two stacks leave it no room
                        Text(paused ? l.candyChainPaused(kinds[0]) : l.candyChainBannerBody)
                            .font(.caption2).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 4)
                ForEach(kinds, id: \.self) { kind in
                    HStack(spacing: 2) {
                        ItemIconView(kind: kind, size: 18)
                        Text("×\(store.itemCount(kind))").font(.caption.weight(.bold)).monospacedDigit()
                    }
                    .fixedSize()
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(l.itemName(kind)) ×\(store.itemCount(kind))")
                }
                Button(l.eggChainStop) { store.stopCandyChains() }
                    .buttonStyle(.pill(prominent: true))
                    .fixedSize()
            }
            .padding(.horizontal, PopoverMetrics.padding).padding(.vertical, 7)
            .frame(width: PopoverMetrics.width)
            .background(Color.orange.opacity(0.16))
            .overlay(alignment: .bottom) { Rectangle().fill(Color.orange.opacity(0.45)).frame(height: 1) }
        }
    }
}
