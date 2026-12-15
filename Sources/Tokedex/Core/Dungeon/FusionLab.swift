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
                  name: DungeonCatalog.named("Cinnabar Lab", "Cinnabar Lab", "グレンラボラトリー", "Laboratorio de Isla Canela",
                                             "Laboratoire de Cramois'Île", "Cinnabar Lab", "Zinnoberinsel-Labor", "Cinnabar Lab"),
                  scene: DungeonScene(draw: DungeonSprites.cinnabarLab, still: 0)),
        FusionLab(id: "johto", region: .johto, legendaries: [243, 244, 245, 249, 250, 251],
                  name: DungeonCatalog.named("Professor Elm's Laboratory", "Professor Elm's Laboratory", "ウツギポケモンけんきゅうじょ",
                                             "Laboratorio del profesor Elm", "Laboratoire du Professeur Orme", "Professor Elm's Laboratory",
                                             "Professor Linds Labor", "Professor Elm's Laboratory"),
                  scene: DungeonScene(draw: DungeonSprites.elmLab, still: 0)),
        FusionLab(id: "hoenn", region: .hoenn, legendaries: [377, 378, 379, 380, 381, 382, 383, 384, 385, 386],
                  name: DungeonCatalog.named("Devon Corporation", "Devon Corporation", "デボンコーポレーション", "Devon S. A.", "Devon SARL",
                                             "Corporação Devon", "Devon Corporation", "Devon Corporation"),
                  scene: DungeonScene(draw: DungeonSprites.devonCorporation, still: 0)),
        FusionLab(id: "sinnoh", region: .sinnoh, legendaries: [483, 484, 487, 486, 488, 492],
                  name: DungeonCatalog.named("Pokémon Research Lab", "Pokémon Research Lab", "ポケモン研究所", "Laboratorio del profesor Serbal",
                                             "Laboratoire du Professeur Sorbier", "Pokémon Research Lab", "Pokémon-Labor",
                                             "Pokémon Research Lab"),
                  scene: DungeonScene(draw: DungeonSprites.rowanLab, still: 0)),
        FusionLab(id: "unova", region: .unova, legendaries: [643, 644, 646, 648, 649],
                  name: DungeonCatalog.named("P2 Laboratory", "P2 Laboratory", "Ｐ２ラボ", "Laboratorio P+P", "Labo P2", "P2 Laboratory",
                                             "P2-Labor", "P2 Laboratory"),
                  scene: DungeonScene(draw: DungeonSprites.p2Laboratory, still: 0))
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
                       bosses: legendaries, unlocks: [.fusionGraduated], region: region,
                       foeStep: PlaceDifficulty.step(of: DungeonID(fusionLab: id).rawValue), name: name, scene: scene)
    }
}
