import SwiftUI

/// The team screen's line over the departure: how many times in a row the dungeon is explored, typed or stepped, and what
/// they cost together (Killian, 2026-12-30).
@MainActor
struct DungeonChainPicker: View {
    let store: CompanionStore
    let dungeon: DungeonID
    @Binding var times: Int
    let most: Int
    /// The number as typed: counted at each key, "Set off" being clicked without Return.
    @State private var typed = "1"

    var body: some View {
        let l = store.l
        let count = Binding { min(max(1, times), most) } set: { times = min(max(1, $0), most) }
        VStack(alignment: .leading, spacing: 3) {
            line(count, l)
            if count.wrappedValue > 1 {
                Text(l.dungeonChainHint).font(.caption2).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
        }
        .onChange(of: typed) { _, text in
            let digits = String(text.filter(\.isNumber).prefix(2))
            if digits != text { typed = digits }
            times = min(max(1, Int(digits) ?? 1), most)
            // Past what the keys allow, the field says what will be done.
            if let asked = Int(digits), asked > most { typed = String(most) }
        }
    }

    private func line(_ count: Binding<Int>, _ l: L) -> some View {
        HStack(spacing: 6) {
            Label(l.dungeonChainTimes, systemImage: "repeat").font(.caption)
            HStack(spacing: 2) {
                TextField("", text: $typed)
                    .textFieldStyle(.roundedBorder).controlSize(.small).multilineTextAlignment(.trailing)
                    .monospacedDigit().frame(width: 34)
                Stepper("", value: Binding { count.wrappedValue } set: { typed = String($0) }, in: 1...most)
                    .labelsHidden().controlSize(.small)
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel(l.dungeonChainTimes)
            if count.wrappedValue > 1 {
                Text(l.dungeonChainCost(TokenFormatter.compact(store.dungeonCost(dungeon) * count.wrappedValue)))
                    .font(.caption2).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.8)
            }
            Spacer(minLength: 0)
        }
    }
}

/// Over every screen while a dungeon is explored in a row: which one is under way, the loot so far, and the button that
/// makes it the last ("un bandeau comme les bonbons"). Once over, it stays until the loot is read or closed.
@MainActor
struct DungeonChainBanner: View {
    let store: CompanionStore
    let nav: PopoverNavigation

    var body: some View {
        if let chain = store.runningDungeonChain {
            ChainBannerStrip(tint: .blue) { running(chain) }
        } else if let chain = store.endedDungeonChain, !nav.showingDungeonChain {
            ChainBannerStrip(tint: .blue) { over(chain) }
        }
    }

    @ViewBuilder
    private func running(_ chain: DungeonChain) -> some View {
        let l = store.l
        glyph(chain.isStopping ? "stop.circle" : "repeat")
        VStack(alignment: .leading, spacing: 1) {
            title(l.dungeonName(chain.dungeon))
            Text(chain.isStopping ? l.dungeonChainLast : l.dungeonChainProgress(chain.current, of: chain.total, won: chain.won))
                .font(.caption2).foregroundStyle(.secondary).monospacedDigit()
                .fixedSize(horizontal: false, vertical: true)
            if chain.lootCount > 0 {
                Button { open() } label: {
                    HStack(spacing: 3) {
                        Text(l.dungeonChainLoot(chain.lootCount)).underline().monospacedDigit()
                        Image(systemName: "chevron.right").font(.system(size: 8, weight: .bold))
                    }
                    .font(.caption.weight(.semibold)).foregroundStyle(Design.actionColor)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        Spacer(minLength: 4)
        // On the last one asked for, there is nothing left to stop.
        if chain.isStopping {
            Button(l.dungeonChainResume) { store.setDungeonChainStopping(false) }.buttonStyle(.pill()).fixedSize()
        } else if !chain.isLast {
            Button(l.eggChainStop) { store.setDungeonChainStopping(true) }.buttonStyle(.pill(prominent: true)).fixedSize()
        }
    }

    @ViewBuilder
    private func over(_ chain: DungeonChain) -> some View {
        let l = store.l
        glyph(chain.isLost ? "xmark.circle" : "checkmark.circle")
        VStack(alignment: .leading, spacing: 1) {
            title(l.dungeonName(chain.dungeon))
            Text(l.dungeonChainEnd(chain))
                .font(.caption2).foregroundStyle(.secondary).monospacedDigit()
                .fixedSize(horizontal: false, vertical: true)
        }
        Spacer(minLength: 4)
        Button(l.changelogOpen) { open() }.buttonStyle(.pill(prominent: true)).fixedSize()
        Button { store.markDungeonChainRead() } label: { Image(systemName: "xmark") }
            .buttonStyle(.borderless).controlSize(.small).foregroundStyle(.secondary)
            .accessibilityLabel(l.close)
    }

    private func open() {
        nav.showingCandyRecap = false
        nav.showingDungeonChain = true
    }

    private func glyph(_ name: String) -> some View {
        Image(systemName: name).font(.callout.weight(.bold)).foregroundStyle(Design.actionColor).accessibilityHidden(true)
    }

    private func title(_ text: String) -> some View {
        Text(text).font(.caption.weight(.semibold)).fixedSize(horizontal: false, vertical: true)
    }
}

/// What a dungeon explored in a row brought back, added up. Left once it is over, it is read.
@MainActor
struct DungeonChainScreen: View {
    let store: CompanionStore
    let onBack: () -> Void

    var body: some View {
        let l = store.l
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Button { onBack() } label: { Label(l.back, systemImage: "chevron.left").labelStyle(.titleAndIcon) }
                    .buttonStyle(.borderless)
                    .keyboardShortcut(.cancelAction)
                Spacer(minLength: 4)
                Text(l.dungeonLootTitle).font(.headline).lineLimit(1).minimumScaleFactor(0.8)
            }
            if let chain = store.dungeonChain { content(chain, l) }
        }
        .padding(PopoverMetrics.padding)
        .frame(height: 520, alignment: .top)
    }

    @ViewBuilder
    private func content(_ chain: DungeonChain, _ l: L) -> some View {
        HStack(spacing: 8) {
            DungeonIcon(id: chain.dungeon, size: 28, boss: nil)
            VStack(alignment: .leading, spacing: 1) {
                Text(l.dungeonName(chain.dungeon)).font(.callout.weight(.semibold))
                Text(chain.isOver ? l.dungeonChainEnd(chain)
                     : l.dungeonChainProgress(chain.current, of: chain.total, won: chain.won))
                    .font(.caption).foregroundStyle(.secondary).monospacedDigit()
                Text(l.dungeonChainCost(TokenFormatter.compact(chain.tokens)))
                    .font(.caption).foregroundStyle(.secondary).monospacedDigit()
            }
        }
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                if chain.loot.isEmpty {
                    Text(l.dungeonChainNoLoot).font(.caption).foregroundStyle(.secondary)
                } else {
                    ExpeditionLootTiles(store: store, loot: chain.loot, doubled: false)
                }
                if !chain.unlocked.isEmpty {
                    Label(l.dungeonUnlocked(chain.unlocked.map(l.dungeonName).joined(separator: ", ")), systemImage: "lock.open.fill")
                        .font(.system(size: 12, weight: .semibold)).fixedSize(horizontal: false, vertical: true)
                }
                ForEach(chain.moves, id: \.self) { move in
                    HStack(spacing: 4) {
                        Image(systemName: "opticaldisc.fill").font(.system(size: 12, weight: .bold)).foregroundStyle(.purple)
                        Text(l.dungeonTechnicalCapsule).font(.system(size: 12))
                        Text("·").foregroundStyle(.secondary)
                        PokemonNameLabel(.move, move, language: store.language).font(.system(size: 12, weight: .semibold))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .reservesScrollerLane()
        }
    }
}
