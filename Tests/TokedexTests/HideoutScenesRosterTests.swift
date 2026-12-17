import XCTest
@testable import Tokedex

/// Ticket 38 (Q143 to Q145): the hideouts' scenes follow the roster at the moment they are drawn.
@MainActor
final class HideoutScenesRosterTests: XCTestCase {
    private typealias Draw = @Sendable (Double, inout EggCanvas) -> Void

    private let before: [VillainTeam: Draw] = [
        .skull: DungeonSprites.skullHideout, .magma: DungeonSprites.magmaHideout, .aqua: DungeonSprites.aquaHideout,
        .galactic: DungeonSprites.galacticHideout, .rocket: DungeonSprites.rocketHideout,
    ]
    private let after: [VillainTeam: Draw] = [
        .rocket: DungeonSprites.rocketHeadquarters, .magma: DungeonSprites.magmaSecretBase, .aqua: DungeonSprites.aquaSecretBase,
        .galactic: DungeonSprites.galacticVeilstone, .plasma: DungeonSprites.nsCastle, .flare: DungeonSprites.lysandreLabs,
        .skull: DungeonSprites.shadyHouse, .aether: DungeonSprites.aetherParadiseIsland, .macroCosmos: DungeonSprites.roseTower,
        .star: DungeonSprites.starCamp, .missFortunes: DungeonSprites.missFortunesCamp,
    ]

    private func roster(_ roster: VillainRoster) {
        let saved = VillainRoster.current
        addTeardownBlock { VillainRoster.current = saved }
        VillainRoster.current = roster
    }

    private func pixels(_ draw: Draw) throws -> Data {
        var canvas = EggCanvas(size: 64)
        draw(0, &canvas)
        return try XCTUnwrap(canvas.image()?.dataProvider?.data as Data?)
    }

    private func pixels(_ image: CGImage?) throws -> Data {
        try XCTUnwrap(image?.dataProvider?.data as Data?)
    }

    func testBeforeTheOpeningTheFiveKeepTheirOldScenes() throws {
        roster(.original)
        for (team, draw) in before {
            XCTAssertEqual(try pixels(DungeonSprites.hideoutImage(team)), try pixels(draw), "\(team)")
            XCTAssertNotEqual(try pixels(DungeonSprites.hideoutImage(team)), try pixels(try XCTUnwrap(after[team])), "\(team)")
        }
    }

    func testFromTheOpeningEveryTeamHasItsNewScene() throws {
        roster(.eleven)
        XCTAssertEqual(Set(after.keys), Set(VillainTeam.allCases))
        for (team, draw) in after {
            XCTAssertEqual(try pixels(DungeonSprites.hideoutImage(team)), try pixels(draw), "\(team)")
        }
    }

    func testAChangeOfRosterInTheSameProcessGivesTheNewImage() throws {
        roster(.original)
        let old = try pixels(DungeonSprites.hideoutImage(.rocket))
        let oldTrimmed = try pixels(DungeonSprites.trimmedHideoutImage(.rocket))
        VillainRoster.current = .eleven
        XCTAssertEqual(try pixels(DungeonSprites.hideoutImage(.rocket)), try pixels(DungeonSprites.rocketHeadquarters))
        XCTAssertNotEqual(try pixels(DungeonSprites.hideoutImage(.rocket)), old)
        XCTAssertNotEqual(try pixels(DungeonSprites.trimmedHideoutImage(.rocket)), oldTrimmed)
        VillainRoster.current = .original
        XCTAssertEqual(try pixels(DungeonSprites.hideoutImage(.rocket)), old)
    }

    func testAetherTakesMacroCosmossGoldAndMacroCosmosTheSeaGreenOfItsTower() {
        XCTAssertTrue(VillainTeam.aether.rgb == (0.86, 0.68, 0.18))
        XCTAssertTrue(VillainTeam.macroCosmos.rgb == (0.25, 0.72, 0.60))
    }
}
