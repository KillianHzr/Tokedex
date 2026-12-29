import SwiftUI

/// A spliced egg of the Bag (`SplicedEgg`), in the Fusions tab: drawn as the two types' eggs fused, named as a fusion
/// egg and nothing more. The fusion it holds is a surprise until it hatches (Killian, 2026-12-15), so no name and no
/// sprite of it is shown here, nor in the confirmation.
@MainActor
struct SplicedEggCard: View {
    let store: CompanionStore
    let nav: PopoverNavigation
    let egg: SplicedEgg

    var body: some View {
        let l = store.l
        let name = l.fusionEggName
        VStack(alignment: .leading, spacing: Design.productCardSpacing) {
            HStack(alignment: .center, spacing: 10) {
                SpriteView(speciesID: nil, size: 30, egg: .fusion(egg.look))
                VStack(alignment: .leading, spacing: Design.productTextSpacing) {
                    Text(name).font(.callout.weight(.semibold)).lineLimit(1)
                    Text(l.splicedEggHint).font(.caption).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    if store.hasActive {
                        Text(l.eggReleaseNote).font(.caption2).foregroundStyle(.tertiary)
                            .lineSpacing(Design.productLineSpacing)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
            }
            ReleaseForEggControls(store: store, nav: nav, detail: "", actionTitle: l.useItem,
                                  isAvailable: store.canUseSplicedEgg(egg.id), unavailableText: l.useNeedsPokemon,
                                  confirmText: l.stoneConfirm(store.displayName, name),
                                  lockedHint: store.isRaisingFossilEggPokemon ? l.fossilEggInProgress : nil, next: .spliced(id: egg.id)) {
                store.useSplicedEgg(egg.id)
            }
        }
        .productCard()
    }
}
