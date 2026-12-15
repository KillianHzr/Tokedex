import Foundation

/// A Fusion Dungeon of the new catalog, one entry of `all` a region: a T5 off the region's ladder and medal.
struct FusionLab: Sendable {
    let id: String
    let region: DungeonRegion
    /// Its boss fuses two different ones, in their default form.
    let legendaries: [Int]
    let name: @Sendable (L) -> String
    let scene: DungeonScene

    static let all: [FusionLab] = [
        FusionLab(id: "kanto", region: .kanto, legendaries: [144, 145, 146, 150, 151],
                  name: DungeonCatalog.named("홍련섬 연구소", "Cinnabar Lab", "グレンじまのけんきゅうじょ", "Laboratorio de Isla Canela",
                                             "Laboratoire de Cramois'Île", "Laboratório da Ilha Cinnabar", "Labor der Zinnoberinsel",
                                             "Лаборатория Синнабара"),
                  scene: DungeonScene(draw: DungeonSprites.cinnabarLab, still: 0))
    ]

    private var generation: Int {
        switch region {
        case .kanto: 1
        case .johto: 2
        case .hoenn: 3
        case .sinnoh: 4
        case .unova: 5
        default: preconditionFailure("\(region) has no Fusion Dungeon")
        }
    }

    var dungeon: Dungeon {
        let wild = FusionCatalog.memberIDs.filter { species in
            SpeciesInfo.all[species]?.generation == generation && SpeciesInfo.all[species]?.isLegendary != true
                && SpeciesInfo.lineRarity(of: species) != .legendary && SpeciesBattleTable.all[species] != nil
        }.sorted()
        return Dungeon(id: DungeonID(fusionLab: id), tier: .t5, teamSize: 6, rules: [], themeTypes: [.psychic], wild: wild,
                       bosses: legendaries, unlocks: [.fusionGraduated], region: region, name: name, scene: scene)
    }
}
