import SwiftUI

/// The Super Splicers' choice: 2 Pokémon among the species graduated that Infinite Fusion lists and the token price,
/// then an egg of their fusion in the Bag (`CompanionStore.useSuperSplicers`). The fusion itself is never drawn nor
/// named: it stays a surprise until the egg hatches (Killian, 2026-12-15).
@MainActor
struct SuperSplicersControls: View {
    let store: CompanionStore
    let nav: PopoverNavigation
    @State private var head: Int?
    @State private var body_: Int?
    @State private var picking: Slot?
    @State private var search = ""
    @State private var confirming = false
    @State private var failed = false

    private enum Slot { case head, body }
    private static let cell: CGFloat = 40

    var body: some View {
        let l = store.l
        VStack(alignment: .leading, spacing: 8) {
            if !store.fusionsOpen {
                Text(l.fusionsNotOpenYet).font(.caption2).foregroundStyle(.tertiary)
            } else {
                HStack(spacing: 10) {
                    slot(head, .head)
                    Image(systemName: "plus").foregroundStyle(.secondary)
                    slot(body_, .body)
                    Spacer()
                }
                if let picking { picker(picking) }
                if let head, let body_ {
                    // The price of the pair (its rarer half's rarity sets it), and what the wallet lacks when it is short.
                    let price = store.superSplicersPrice(head: head, body: body_)
                    let affordable = store.canAffordSuperSplicers(head: head, body: body_)
                    HStack(spacing: 4) {
                        Text(l.shopPriceLabel).foregroundStyle(.tertiary)
                        Text(TokenFormatter.compact(price)).foregroundStyle(.secondary)
                    }
                    .font(.caption2).monospacedDigit()
                    if confirming {
                        HStack(spacing: 8) {
                            Text(l.superSplicersConfirm).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
                            Spacer()
                            Button(l.use) {
                                if store.useSuperSplicers(head: head, body: body_) {
                                    self.head = nil
                                    self.body_ = nil
                                } else {
                                    failed = true
                                }
                                confirming = false
                            }
                            .buttonStyle(.pill(prominent: true))
                            Button(l.cancel) { confirming = false }
                                .buttonStyle(.borderless).controlSize(.small)
                        }
                    } else if affordable {
                        HStack {
                            Text(l.splicedEggHint).font(.caption2).foregroundStyle(.tertiary)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer()
                            Button(l.useItem) { confirming = true }.buttonStyle(.pill())
                        }
                    } else {
                        Text(l.shopMissing(TokenFormatter.compact(max(0, price - store.availableTokens))))
                            .font(.caption2).foregroundStyle(.tertiary)
                    }
                    ActionFailedNote(failed: $failed, text: l.actionFailed)
                } else {
                    Text(l.superSplicersPick).font(.caption2).foregroundStyle(.tertiary)
                }
            }
        }
    }

    /// A Pokémon to pick, named once picked.
    private func slot(_ id: Int?, _ which: Slot) -> some View {
        Button { picking = picking == which ? nil : which } label: {
            VStack(spacing: 2) {
                if let id {
                    SpriteView(speciesID: id, size: 32, sameScale: true)
                } else {
                    Image(systemName: "questionmark.circle").font(.system(size: 22)).foregroundStyle(.secondary)
                        .frame(width: 32, height: 32)
                }
                if let id { Text(name(id)).font(.caption2.weight(.semibold)).lineLimit(1) }
            }
        }
        .buttonStyle(.borderless)
    }

    private func picker(_ which: Slot) -> some View {
        let query = search.trimmingCharacters(in: .whitespaces).lowercased()
        let ids = store.superSplicersChoices.filter { id in
            guard !query.isEmpty else { return true }
            return String(id) == query || name(id).lowercased().contains(query)
        }
        return VStack(alignment: .leading, spacing: 6) {
            TextField(store.l.dexSearchPlaceholder, text: $search).textFieldStyle(.roundedBorder).font(.system(size: 12))
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(Self.cell), spacing: 4), count: 7), spacing: 4) {
                    ForEach(ids, id: \.self) { id in
                        Button {
                            if which == .head { head = id } else { body_ = id }
                            picking = nil
                            confirming = false
                            search = ""
                        } label: {
                            SpriteView(speciesID: id, size: Self.cell - 4, sameScale: true)
                                .frame(width: Self.cell, height: Self.cell)
                        }
                        .buttonStyle(.borderless)
                        .hoverTip(name(id))
                    }
                }
                .reservesScrollerLane()
            }
            .frame(height: 160)
        }
    }

    private func name(_ id: Int) -> String {
        PokemonNameDisplayStore.shared.names[PokemonNameResource(kind: .pokemonSpecies, name: "\(id)")]
            .flatMap(store.language.resolveName) ?? "#\(id)"
    }
}
