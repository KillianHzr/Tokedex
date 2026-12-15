import Foundation

extension FusionKey {
    /// Each half in the form a hatch records it in (a default boss fusion has none, the Pokédex entry of its egg has them).
    var normalized: FusionKey {
        FusionKey(head: head, headForm: PokemonForm.resolved(speciesID: head, form: headForm),
                  body: body, bodyForm: PokemonForm.resolved(speciesID: body, form: bodyForm))
    }
}
