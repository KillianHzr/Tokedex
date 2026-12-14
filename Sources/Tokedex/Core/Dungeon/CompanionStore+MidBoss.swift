import Foundation

extension CompanionStore {
    /// What the Mid-Boss's capture gives, settled at the departure as the final boss's is (`startExpedition`).
    func settleMidBoss(_ e: inout Expedition, shinyDenominator: Int) {
        guard var mid = e.midBoss else { return }
        let species = mid.boss.speciesID
        let reward = bossReward(species, form: mid.boss.form)
        if reward != .ownEgg { mid.reward = reward }
        let forcedShiny = reward == .ownEgg && SpeciesInfo.lineRarity(of: species) == .legendary && hasCaughtBoss(species, form: mid.boss.form)
        if forcedShiny { mid.boss.isShiny = true }
        if recoversShiny(reward: reward, species: species, isShiny: mid.boss.isShiny) { mid.reward = nil }
        if !forcedShiny { e.note(.bossShiny, odds: 1 / Double(max(1, shinyDenominator)), hit: mid.boss.isShiny) }
        e.midBoss = mid
    }
}
