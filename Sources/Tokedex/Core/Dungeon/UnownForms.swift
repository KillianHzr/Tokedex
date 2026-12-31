import Foundation

extension ExpeditionEngine {
    /// A form the player lacks while one is left, else any (Q28).
    static func unownForm(owned: Set<PokemonForm>, random: inout BattleRandom) -> PokemonForm {
        let all = PokemonForm.forms(speciesID: PokemonForm.unownSpeciesID)
        let missing = all.filter { !owned.contains($0) }
        let pool = missing.isEmpty ? all : missing
        return pool[random.below(pool.count)]
    }

    /// The wild Unowns of a v2 place, each in its own form (the draw takes none of the foes' other rolls in a v1 dungeon).
    static func assignUnownForms(_ foes: inout [BattlerSpec], dungeon: Dungeon, owned: Set<PokemonForm>,
                                 random: inout BattleRandom) {
        guard dungeon.id.isPlace else { return }
        var taken = owned
        for i in foes.indices where foes[i].speciesID == PokemonForm.unownSpeciesID {
            let form = unownForm(owned: taken, random: &random)
            foes[i].form = form
            taken.insert(form)
        }
    }
}

extension CompanionStore {
    func ownedUnownForms(for dungeon: Dungeon) -> Set<PokemonForm> {
        guard dungeon.id.isPlace, dungeon.wild.contains(PokemonForm.unownSpeciesID)
                || dungeon.bosses.contains(PokemonForm.unownSpeciesID) else { return [] }
        return state.collectedForms(speciesID: PokemonForm.unownSpeciesID)
    }

    /// An Unown boss in a form the player lacks gives its own egg, whatever the species already caught; a Fusion
    /// Dungeon's boss gives the egg of its exact fusion once (F29).
    func bossReward(for boss: ExpeditionBoss, in id: DungeonID) -> Expedition.BossReward {
        if id.isPlace, boss.speciesID == PokemonForm.unownSpeciesID, let form = boss.form,
           !state.collectedForms(speciesID: boss.speciesID).contains(form) { return .ownEgg }
        if id.isFusionLab, let fusion = boss.fusion { return state.dungeons.wonFusionEgg(fusion) ? .lootOnly : .ownEgg }
        return bossReward(for: boss)
    }
}
