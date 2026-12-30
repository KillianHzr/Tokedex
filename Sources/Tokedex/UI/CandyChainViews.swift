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

/// Over every screen of the app while candies are given at each hatch: how many are left, what they brought new, and the
/// button that stops it at once (Killian, 2026-12-29: "pour qu'on puisse désactiver vite et facilement et qu'on l'oublie
/// pas"). Once over, it stays until what was new is read or closed.
@MainActor
struct CandyChainBanner: View {
    let store: CompanionStore
    let nav: PopoverNavigation

    var body: some View {
        let kinds = store.chainedCandies
        if !kinds.isEmpty {
            ChainBannerStrip(tint: .orange) { running(kinds) }
        } else if store.candyRecapWaits, !nav.showingCandyRecap {
            ChainBannerStrip(tint: .orange) { over }
        }
    }

    @ViewBuilder
    private func running(_ kinds: [ItemKind]) -> some View {
        let l = store.l
        // Two chains: one of them serves whatever hatches.
        let paused = kinds.count == 1 && !store.nextHatchTakes(kinds[0])
        let news = store.candyRecapNews.count
        glyph(paused ? "pause.circle" : "repeat")
        VStack(alignment: .leading, spacing: 1) {
            title(l.candyChainBannerTitle)
            // What is new takes the line that says how it works; two stacks leave it no room.
            if paused || (kinds.count == 1 && news == 0) {
                Text(paused ? l.candyChainPaused(kinds[0]) : l.candyChainBannerBody)
                    .font(.caption2).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if news > 0 {
                Button { nav.showingDungeonChain = false; nav.showingCandyRecap = true } label: {
                    HStack(spacing: 3) {
                        Text(l.candyRecapCount(news)).underline()
                        Image(systemName: "chevron.right").font(.system(size: 8, weight: .bold))
                    }
                    .font(.caption.weight(.semibold)).foregroundStyle(Color.readableOrange)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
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

    @ViewBuilder
    private var over: some View {
        let l = store.l
        glyph("checkmark.circle")
        VStack(alignment: .leading, spacing: 1) {
            title(l.candyRecapOver)
            Text(l.candyRecapCount(store.candyRecapNews.count)).font(.caption2).foregroundStyle(.secondary)
        }
        Spacer(minLength: 4)
        Button(l.changelogOpen) { nav.showingDungeonChain = false; nav.showingCandyRecap = true }
            .buttonStyle(.pill(prominent: true))
            .fixedSize()
        Button { store.markCandyRecapRead() } label: { Image(systemName: "xmark") }
            .buttonStyle(.borderless).controlSize(.small).foregroundStyle(.secondary)
            .accessibilityLabel(l.close)
    }

    private func glyph(_ name: String) -> some View {
        Image(systemName: name).font(.callout.weight(.bold)).foregroundStyle(Color.readableOrange).accessibilityHidden(true)
    }

    private func title(_ text: String) -> some View {
        Text(text).font(.caption.weight(.semibold)).fixedSize(horizontal: false, vertical: true)
    }
}

/// A banner over every screen while something goes on by itself: the candies, a dungeon explored in a row.
@MainActor
struct ChainBannerStrip<Content: View>: View {
    let tint: Color
    @ViewBuilder let content: Content

    var body: some View {
        HStack(spacing: 8) { content }
            .padding(.horizontal, PopoverMetrics.padding).padding(.vertical, 7)
            .frame(width: PopoverMetrics.width)
            .background(tint.opacity(0.16))
            .overlay(alignment: .bottom) { Rectangle().fill(tint.opacity(0.45)).frame(height: 1) }
    }
}

/// What the candies given at each hatch brought new, and nothing else (Killian, 2026-12-29): the shinies, costumes, forms,
/// fusions and Pokémon the collection did not have, the rarest first. Left once they are over, it is read.
@MainActor
struct CandyRecapScreen: View {
    let store: CompanionStore
    let onBack: () -> Void

    /// A sprite's size, five to a row with their names.
    private static let cell: CGFloat = 44

    var body: some View {
        let l = store.l
        let news = store.candyRecapNews
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Button { onBack() } label: { Label(l.back, systemImage: "chevron.left").labelStyle(.titleAndIcon) }
                    .buttonStyle(.borderless)
                    .keyboardShortcut(.cancelAction)
                Spacer(minLength: 4)
                Text(l.candyRecapTitle).font(.headline).lineLimit(1).minimumScaleFactor(0.8)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(NewCatch.Kind.allCases, id: \.self) { kind in
                        let cells = news.filter { $0.kind == kind }
                        if !cells.isEmpty { section(kind, cells, l) }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .reservesScrollerLane()
            }
        }
        .padding(PopoverMetrics.padding)
        .frame(height: 520, alignment: .top)
    }

    private func section(_ kind: NewCatch.Kind, _ cells: [NewCatch], _ l: L) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(l.newCatchKind(kind)).font(.subheadline.weight(.semibold))
                Text("\(cells.count)").font(.caption.weight(.semibold)).foregroundStyle(.secondary).monospacedDigit()
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4, alignment: .top), count: 5), alignment: .leading,
                      spacing: 8) {
                ForEach(cells) { cell($0, l) }
            }
        }
    }

    private func cell(_ new: NewCatch, _ l: L) -> some View {
        VStack(spacing: 1) {
            Group {
                if let fusion = new.fusion {
                    FusionSpriteView(key: fusion, size: Self.cell, shiny: new.isShiny)
                } else {
                    SpriteView(speciesID: new.speciesID, size: Self.cell, shiny: new.isShiny, form: new.form, sameScale: true)
                }
            }
            .frame(width: Self.cell, height: Self.cell)
            .overlay(alignment: .topTrailing) {
                if new.isShiny {
                    Image(systemName: "sparkles").font(.system(size: 10, weight: .bold)).foregroundStyle(Color.readableOrange)
                }
            }
            name(new, l).font(.system(size: 10, weight: .medium)).multilineTextAlignment(.center)
                .lineLimit(2).minimumScaleFactor(0.85)
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func name(_ new: NewCatch, _ l: L) -> some View {
        if let fusion = new.fusion {
            Text(store.fusionName(fusion, language: store.language) ?? "…")
                .task(id: fusion) { await store.loadFusionNames(fusion) }
        } else if let costume = PikachuCostume(speciesID: new.speciesID, form: new.form) {
            Text(l.pikachuCostumeName(costume))
        } else if let name = new.names.flatMap(store.language.resolveName) {
            if new.kind == .form {
                Text(store.formDisplayName(name, speciesID: new.speciesID, form: new.form)).loadsFormNames(new.speciesID)
            } else {
                Text(name)
            }
        } else {
            PokemonNameLabel(.pokemonSpecies, String(new.speciesID), language: store.language)
        }
    }
}
