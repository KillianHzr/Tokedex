import XCTest
@testable import Tokedex

/// The five Fusion Dungeons, Kanto to Unova (F1, F5, F9, F10, F14).
@MainActor
final class FusionLabRegionsTests: XCTestCase {
    private let legendaries: [DungeonRegion: [Int]] = [
        .kanto: [144, 145, 146, 150, 151],
        .johto: [243, 244, 245, 249, 250, 251],
        .hoenn: [377, 378, 379, 380, 381, 382, 383, 384, 385, 386],
        .sinnoh: [483, 484, 487, 486, 488, 492],
        .unova: [643, 644, 646, 648, 649]
    ]
    private let wildCounts: [DungeonRegion: ClosedRange<Int>] = [
        .kanto: 146...146, .johto: 94...94, .hoenn: 65...65, .sinnoh: 57...57, .unova: 42...42
    ]

    private func lab(_ region: DungeonRegion) -> FusionLab { FusionLab.all.first { $0.region == region }! }
    private func id(_ region: DungeonRegion) -> DungeonID { DungeonID(fusionLab: lab(region).id) }

    private func pixels(_ scene: DungeonScene) -> [UInt8] {
        var canvas = EggCanvas(size: 64)
        scene.draw(scene.still, &canvas)
        return canvas.pixels
    }

    func testThereIsOneFusionDungeonPerRegionFromKantoToUnovaAndNoOtherDoes() {
        XCTAssertEqual(FusionLab.all.map(\.region), [.kanto, .johto, .hoenn, .sinnoh, .unova])
        XCTAssertEqual(Set(FusionLab.all.map(\.id)).count, 5)
        XCTAssertEqual(DungeonCatalog.all.filter(\.id.isFusionLab).count, 5)
        for region in [DungeonRegion.kalos, .alola, .galar, .hisui, .paldea] {
            XCTAssertFalse(DungeonCatalog.all.contains { $0.id.isFusionLab && $0.region == region }, "\(region)")
        }
        XCTAssertNil(DungeonID(rawValue: "fusionLab.kalos"))
    }

    func testEachOnesBossesAreItsRegionsLegendariesInTheirDefaultForm() {
        for (region, species) in legendaries {
            let dungeon = DungeonCatalog.dungeon(id(region))
            XCTAssertEqual(dungeon.bosses, species, "\(region)")
            XCTAssertTrue(dungeon.bossForms.isEmpty, "\(region)")
            XCTAssertFalse(dungeon.bosses.contains(493), "Arceus")
        }
    }

    func testEachIsAT5WithNoConditionNoSecretAndNoMidBoss() {
        for region in legendaries.keys {
            let dungeon = DungeonCatalog.dungeon(id(region))
            XCTAssertEqual(dungeon.tier, .t5, "\(region)")
            XCTAssertEqual(dungeon.floors, 15, "\(region)")
            XCTAssertEqual(dungeon.region, region)
            XCTAssertEqual(dungeon.rules.map(L(.fr).dungeonRule), ["Fusions seulement"], "\(region)")
            XCTAssertEqual(dungeon.unlocks, [.wonRegionTier(region, .t4), .fusionsGraduated(6)])
            XCTAssertTrue(dungeon.conditions.isEmpty, "\(region), Regigigas included")
            XCTAssertTrue(dungeon.secrets.isEmpty, "\(region)")
            XCTAssertTrue(dungeon.midBosses.isEmpty, "\(region)")
        }
    }

    func testEachOnesWildPokemonAreItsRegionsNonLegendarySpeciesKnownToInfiniteFusion() {
        let generations: [DungeonRegion: Int] = [.kanto: 1, .johto: 2, .hoenn: 3, .sinnoh: 4, .unova: 5]
        for (region, generation) in generations {
            let dungeon = DungeonCatalog.dungeon(id(region))
            XCTAssertTrue(wildCounts[region]!.contains(dungeon.wild.count), "\(region) \(dungeon.wild.count)")
            for species in dungeon.wild {
                XCTAssertTrue(FusionCatalog.contains(species), "\(species)")
                XCTAssertEqual(SpeciesInfo.all[species]?.generation, generation, "\(species)")
                XCTAssertNotEqual(SpeciesInfo.all[species]?.isLegendary, true, "\(species)")
            }
        }
    }

    func testEachBossFusesTwoDifferentLegendariesOfItsRegion() throws {
        for (region, species) in legendaries {
            let dungeon = DungeonCatalog.dungeon(id(region))
            let context = ExpeditionContext(tier: .t5, shinyDenominator: 64, now: Date(timeIntervalSince1970: 1_800_000_000))
            let team = [248, 384, 150, 445, 149, 376].enumerated().compactMap { i, s in
                BattlerSpec.make(id: "m\(i)", speciesID: s, level: 100, hpFactor: 40, statFactor: 3)
                    .map { ExpeditionMember(entryID: "m\(i)", spec: $0) }
            }
            var heads = Set<Int>()
            for seed in 0..<60 {
                let e = ExpeditionEngine.start(dungeon: dungeon, team: team, rules: [], teamSize: 6, seed: UInt64(seed),
                                               cost: 1000, berries: [:], revives: [:], context: context)
                let fusion = try XCTUnwrap(e.boss.fusion, "\(region) \(seed)")
                XCTAssertNotEqual(fusion.head, fusion.body)
                XCTAssertTrue(species.contains(fusion.head) && species.contains(fusion.body), "\(region)")
                heads.insert(fusion.head)
            }
            XCTAssertGreaterThan(heads.count, 2, "\(region)")
        }
    }

    func testTheOfficialNamesOfTheFiveLabs() {
        let expected: [DungeonRegion: [AppLanguage: String]] = [
            .kanto: [.fr: "Laboratoire de Cramois'Île", .en: "Cinnabar Lab", .de: "Zinnoberinsel-Labor",
                     .es: "Laboratorio de Isla Canela", .ja: "グレンラボラトリー", .ko: "Cinnabar Lab", .pt: "Cinnabar Lab", .ru: "Cinnabar Lab"],
            .johto: [.fr: "Laboratoire du Prof. Orme", .en: "Prof. Elm's Laboratory", .de: "Prof. Linds Labor",
                     .es: "Laboratorio del Profesor Elm", .ja: "ウツギポケモンけんきゅうじょ", .ko: "Prof. Elm's Laboratory",
                     .pt: "Prof. Elm's Laboratory", .ru: "Prof. Elm's Laboratory"],
            .hoenn: [.fr: "Devon SARL", .en: "Devon Corporation", .de: "Devon Corporation", .es: "Devon S. A.",
                     .ja: "デボンコーポレーション", .pt: "Corporação Devon", .ko: "Devon Corporation", .ru: "Devon Corporation"],
            .sinnoh: [.fr: "Laboratoire du Prof. Sorbier", .en: "Pokémon Research Lab", .de: "Pokémon-Labor",
                      .es: "Laboratorio del Profesor Serbal", .ja: "ポケモン研究所", .ko: "Pokémon Research Lab",
                      .pt: "Pokémon Research Lab", .ru: "Pokémon Research Lab"],
            .unova: [.fr: "Labo P2", .en: "P2 Laboratory", .de: "P2-Labor", .es: "Laboratorio P+P", .ja: "Ｐ２ラボ",
                     .ko: "P2 Laboratory", .pt: "P2 Laboratory", .ru: "P2 Laboratory"]
        ]
        for (region, names) in expected {
            XCTAssertEqual(names.count, 8)
            for (language, name) in names {
                XCTAssertEqual(DungeonCatalog.dungeon(id(region)).name(L(language)), name, "\(region) \(language)")
            }
        }
    }

    func testTheLegacyLabKeepsItsName() {
        XCTAssertEqual(DungeonCatalog.dungeon(.cinnabarLab).name(L(.fr)), "Labo de Cramois'Île")
        XCTAssertEqual(DungeonCatalog.dungeon(.cinnabarLab).name(L(.ko)), "홍련섬 연구소")
    }

    func testTheFourNewLabsHaveASceneOfTheirOwn() {
        let all = FusionLab.all.map { pixels($0.scene) }
        XCTAssertEqual(Set(all).count, 5)
        let provisional = pixels(PlaceScenes.provisional)
        for lab in FusionLab.all { XCTAssertNotEqual(pixels(lab.scene), provisional, lab.id) }
        for region in [DungeonRegion.johto, .hoenn, .sinnoh, .unova] {
            XCTAssertNotEqual(pixels(lab(region).scene), pixels(lab(.kanto).scene), "\(region)")
        }
    }

    func testEachSceneLeavesTheCanvasNeitherEmptyNorBare() {
        for lab in FusionLab.all {
            let p = pixels(lab.scene)
            XCTAssertGreaterThan(stride(from: 3, to: p.count, by: 4).filter { p[$0] > 0 }.count, 400, lab.id)
        }
    }

    func testTheMenuBarCropOfEachLabKeepsEnoughToRead() throws {
        for lab in FusionLab.all {
            let image = try XCTUnwrap(DungeonSprites.trimmedImage(DungeonID(fusionLab: lab.id)), lab.id)
            XCTAssertGreaterThanOrEqual(image.height, 24, lab.id)
            XCTAssertGreaterThanOrEqual(image.width, 24, lab.id)
            let layout = AppDelegate.menuBarLayout(for: CGSize(width: image.width, height: image.height), up: false)
            XCTAssertGreaterThanOrEqual(layout.rect.height, 12, lab.id)
        }
    }
}
