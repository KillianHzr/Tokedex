import SwiftUI

/// What a place closed by a condition waits for: the species still to beat (Q46).
@MainActor
struct PlaceConditionLine: View {
    let store: CompanionStore
    let species: [Int]

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Image(systemName: "circle")
            VStack(alignment: .leading, spacing: 0) {
                Text(store.l.placeConditionIntro)
                PokemonNameLabel(items: species.map { PokemonNameItem(resource: .init(kind: .pokemonSpecies, name: String($0))) },
                                 language: store.language)
            }
        }
        .font(.caption).foregroundStyle(.secondary)
    }
}
