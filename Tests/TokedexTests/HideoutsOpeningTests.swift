import XCTest
@testable import Tokedex

/// Ticket 36 (Q100, Q101): the eleven hideouts and their rules wait for the opening day, the five of before stand until
/// then, and the fusion items are stolen from that day on.
@MainActor
final class HideoutsOpeningTests: XCTestCase {
    private final class Clock: @unchecked Sendable { var date: Date; init(_ date: Date) { self.date = date } }

    private func at(_ iso: String) -> Date { ISO8601DateFormatter().date(from: iso)! }
    private let eve = "2026-12-31T23:59:00+01:00"
    private let opening = "2027-01-01T00:00:00+01:00"
    private let fusionItems: [ItemKind] = [.fusionCandy, .fusionEgg, .uncommonFusionEgg, .dnaReverser, .rareFusionEgg,
                                           .legendaryFusionEgg, .superSplicers]
    private let original: [VillainTeam] = [.skull, .magma, .aqua, .galactic, .rocket]
    private let added: [VillainTeam] = [.plasma, .flare, .aether, .macroCosmos, .star, .missFortunes]

    private func graduated(_ id: Int) -> DexEntry {
        var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common,
                             caughtAt: Date(timeIntervalSince1970: 1_790_000_000))
        entry.id = "g\(id)"
        return entry
    }

    private func fileURL() -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("hideouts-opening-\(UUID().uuidString).json")
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return url
    }

    private func store(at url: URL? = nil, clock: Clock, dex: [DexEntry] = [],
                       prepare: ((inout CompanionState) -> Void)? = nil) throws -> CompanionStore {
        let file = url ?? fileURL()
        if let prepare {
            var st = CompanionState()
            st.installBaselineSet = true
            st.lastDate = "d"
            st.claimedTodayTokensByProvider = ["test": 0]
            st.dex = dex
            st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
            st.wishingPiecesGiven = true
            prepare(&st)
            try JSONEncoder().encode(st).write(to: file)
        }
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { clock.date }, fileURL: file, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    private func tick(_ s: CompanionStore) {
        s.update(todayTokensByProvider: [:], todayDate: "2027-01-01", monthTotal: 0, burnTier: .idle,
                 limitWarning: false, hasUsageData: false)
    }

    // MARK: The switch

    func testTheRosterSwitchesAtMidnightInParisWhateverTheZone() {
        XCTAssertEqual(VillainRoster.at(at(eve)), .original)
        XCTAssertEqual(VillainRoster.at(at(opening)), .eleven)
        XCTAssertEqual(VillainRoster.at(at("2026-12-31T22:59:59Z")), .original)
        XCTAssertEqual(VillainRoster.at(at("2026-12-31T23:00:00Z")), .eleven)
        XCTAssertEqual(VillainRoster.at(at("2026-12-31T17:59:00-05:00")), .original)
        XCTAssertEqual(VillainRoster.at(at("2026-12-31T18:00:00-05:00")), .eleven)
        XCTAssertEqual(VillainRoster.at(at("2027-01-01T07:59:00+09:00")), .original)
        XCTAssertEqual(VillainRoster.at(at("2027-01-01T08:00:00+09:00")), .eleven)
    }

    func testTheStoreFollowsItsClockAcrossMidnightWithoutARestart() throws {
        let clock = Clock(at(eve))
        let s = try store(clock: clock)
        XCTAssertEqual(VillainRoster.current, .original)
        XCTAssertEqual(VillainTeam.teams(for: .t4), [.galactic])
        clock.date = at(opening)
        tick(s)
        XCTAssertEqual(VillainRoster.current, .eleven)
        XCTAssertEqual(Set(VillainTeam.teams(for: .t4)), [.galactic, .plasma, .flare])
    }

    // MARK: Before the opening, the five of 7fbf2c7

    func testBeforeTheOpeningOneTeamStandsForEachTierAsBefore() throws {
        _ = try store(clock: Clock(at(eve)))
        let perTier: [DungeonTier: VillainTeam] = [.t1: .skull, .t2: .magma, .t3: .aqua, .t4: .galactic, .t5: .rocket]
        var random = BattleRandom(seed: 9)
        for (tier, team) in perTier {
            XCTAssertEqual(VillainTeam.teams(for: tier), [team])
            for _ in 0..<50 { XCTAssertEqual(VillainTeam.team(for: tier, random: &random), team) }
            XCTAssertEqual(team.tier, tier)
            XCTAssertEqual(DungeonCatalog.dungeon(team.hideoutID).tier, tier)
        }
        for team in added { XCTAssertFalse(VillainTeam.teams(for: team.tier).contains(team), "\(team)") }
    }

    func testMissFortunesExistNowhereBeforeTheOpeningAndShareT1WithSkullAndStarAfter() throws {
        _ = try store(clock: Clock(at(eve)))
        XCTAssertEqual(VillainRoster.original.teams, original)
        XCTAssertFalse(VillainTeam.teams(for: .t1).contains(.missFortunes))
        var random = BattleRandom(seed: 4)
        for _ in 0..<300 { XCTAssertEqual(VillainTeam.team(for: .t1, random: &random), .skull) }

        _ = try store(clock: Clock(at(opening)))
        XCTAssertEqual(Set(VillainTeam.teams(for: .t1)), [.skull, .star, .missFortunes])
        var counts: [VillainTeam: Int] = [:]
        for _ in 0..<9000 { counts[VillainTeam.team(for: .t1, random: &random), default: 0] += 1 }
        for team in [VillainTeam.skull, .star, .missFortunes] { XCTAssertEqual(Double(counts[team] ?? 0), 3000, accuracy: 300, "\(team)") }
        XCTAssertEqual(L(.fr).villainHideoutName(.missFortunes), "Camp des Détroussœurs")
    }

    func testBeforeTheOpeningArthurKeepsHisOldTeam() throws {
        _ = try store(clock: Clock(at(eve)))
        XCTAssertEqual(VillainTeam.aqua.leaderTeam, [319, 342, 73])
        var random = BattleRandom(seed: 1)
        let specs = VillainRules.leaderSpecs(.aqua, tier: .t3, random: &random)
        XCTAssertEqual(specs.map(\.id), ["leader-0-319", "leader-1-342", "leader-2-73"])
        XCTAssertEqual(VillainTeam.rocket.leaderTeam, [150, 53, 34])
        XCTAssertEqual(VillainTeam.skull.leaderTeam, [768, 168, 127])
    }

    func testBeforeTheOpeningMaxieAndCyrusHaveNoLegendary() throws {
        _ = try store(clock: Clock(at(eve)))
        XCTAssertEqual(VillainTeam.magma.leaderTeam, [323, 169, 262])
        XCTAssertEqual(VillainTeam.galactic.leaderTeam, [461, 430, 130])
    }

    func testBeforeTheOpeningGiovanniLeadsWithMewtwo() throws {
        _ = try store(clock: Clock(at(eve)))
        XCTAssertEqual(VillainTeam.rocket.leaderTeam, [150, 53, 34])
        XCTAssertEqual(VillainTeam.rocket.leaderForms, [ArmoredMewtwo.form, nil, nil])
        XCTAssertEqual(DungeonCatalog.dungeon(VillainTeam.rocket.hideoutID).bosses, [150])
        XCTAssertEqual(DungeonCatalog.dungeon(VillainTeam.magma.hideoutID).bosses, [323])
    }

    func testFromTheOpeningArthurTakesHisTeamFromTheGames() throws {
        _ = try store(clock: Clock(at(opening)))
        XCTAssertEqual(VillainTeam.aqua.leaderTeam, [319, 169, 262])
        XCTAssertEqual(VillainTeam.aqua.tier, .t2)
    }

    func testBeforeTheOpeningTheHideoutsAreNamedAfterTheirTeam() throws {
        let clock = Clock(at(eve))
        _ = try store(clock: clock)
        let old: [AppLanguage: (String) -> String] = [
            .ko: { "\($0) 아지트" }, .en: { "\($0) Hideout" }, .ja: { "\($0)のアジト" }, .es: { "Guarida: \($0)" },
            .fr: { "Repaire de la \($0)" }, .pt: { "Esconderijo: \($0)" }, .de: { "Versteck: \($0)" }, .ru: { "Логово: \($0)" },
        ]
        for team in original {
            for language in AppLanguage.allCases {
                let l = L(language)
                let expected = try XCTUnwrap(old[language])(l.villainTeamName(team))
                XCTAssertEqual(l.villainHideoutName(team), expected, "\(team) \(language)")
                XCTAssertEqual(l.dungeonName(team.hideoutID), expected, "\(team) \(language)")
            }
        }
        XCTAssertEqual(L(.fr).villainHideoutName(.skull), "Repaire de la Team Skull")
        XCTAssertEqual(L(.fr).villainHideoutName(.rocket), "Repaire de la Team Rocket")
    }

    func testFromTheOpeningTheHideoutsCarryTheNamesOfTheirPlaces() throws {
        _ = try store(clock: Clock(at(opening)))
        XCTAssertEqual(L(.fr).villainHideoutName(.skull), "Manoir Chelou")
        XCTAssertEqual(L(.fr).villainHideoutName(.rocket), "QG de la Team Rocket")
        XCTAssertEqual(L(.fr).villainHideoutName(.plasma), "Palais de N")
    }

    func testTheArmorStaysAtTheRocketChestBeforeAndAfter() throws {
        for iso in [eve, opening] {
            _ = try store(clock: Clock(at(iso)))
            for team in VillainTeam.allCases {
                let table = VillainRules.leaderChestTable(team)
                XCTAssertEqual(table.contains { $0.drop == .armoredMewtwo }, team == .rocket, "\(team) \(iso)")
                XCTAssertEqual(table.reduce(0) { $0 + $1.weight }, 1000, "\(team) \(iso)")
            }
        }
    }

    // MARK: The day's thief

    private func thief(bag: [String: Int]) throws -> VillainAmbush? {
        let day = "2026-12-20"
        let minute = VillainRules.minute(day)
        var parts = DateComponents(year: 2026, month: 12, day: 20, hour: minute / 60, minute: minute % 60)
        parts.timeZone = .current
        let when = try XCTUnwrap(Calendar(identifier: .iso8601).date(from: parts))
        let s = try store(clock: Clock(when), dex: [150, 384, 248, 445, 149, 376].map(graduated)) {
            $0.dungeons.wins[DungeonID.viridianForest.rawValue] = 1
            $0.inventory = bag
        }
        s.settleVillainAmbush()
        return s.villainAmbushes.first
    }

    func testBeforeTheOpeningTheDaysThiefIsTheTeamOfThatTier() throws {
        XCTAssertEqual(try thief(bag: ["masterBall": 1])?.team, .galactic)
        XCTAssertEqual(try thief(bag: ["rareEgg": 1])?.team, .aqua)
        XCTAssertEqual(try thief(bag: ["ultraBall": 3])?.team, .magma)
        XCTAssertEqual(try thief(bag: ["rareCandy": 5])?.team, .skull)
    }

    // MARK: Q101, the fusion items

    func testBeforeTheOpeningNoFusionItemIsStolen() throws {
        _ = try store(clock: Clock(at(eve)))
        for kind in fusionItems { XCTAssertNil(VillainRules.tier(of: kind), "\(kind)") }
        let bag = Dictionary(uniqueKeysWithValues: fusionItems.map { ($0, 5) })
        var random = BattleRandom(seed: 3)
        XCTAssertNil(VillainRules.target(bag, random: &random))
    }

    func testFromTheOpeningTheFusionItemsAreStolenAtTheirEquivalentsTier() throws {
        _ = try store(clock: Clock(at(opening)))
        let expected: [ItemKind: DungeonTier] = [
            .fusionCandy: .t1, .fusionEgg: .t2, .uncommonFusionEgg: .t2, .dnaReverser: .t2, .rareFusionEgg: .t3,
            .legendaryFusionEgg: .t4, .superSplicers: .t4,
        ]
        for kind in fusionItems { XCTAssertEqual(VillainRules.tier(of: kind), expected[kind], "\(kind)") }
        XCTAssertEqual(VillainRules.tier(of: .rareCandy), .t1)
        XCTAssertEqual(VillainRules.count(of: .fusionCandy, have: 40), 20)
        XCTAssertEqual(VillainRules.count(of: .fusionCandy, have: 8), 4)
        XCTAssertEqual(VillainRules.count(of: .fusionCandy, have: 2), 2)
        XCTAssertEqual(VillainRules.count(of: .dnaReverser, have: 9), 3)
        XCTAssertEqual(VillainRules.count(of: .fusionEgg, have: 2), 2)
        XCTAssertEqual(VillainRules.count(of: .rareFusionEgg, have: 5), 1)
        XCTAssertEqual(VillainRules.count(of: .legendaryFusionEgg, have: 5), 1)
        XCTAssertEqual(VillainRules.count(of: .superSplicers, have: 5), 1)
    }

    func testFromTheOpeningAThiefTakesTheFusionItemOfItsTier() throws {
        let clock = Clock(at(opening))
        let day = "2027-01-02"
        let minute = VillainRules.minute(day)
        var parts = DateComponents(year: 2027, month: 1, day: 2, hour: minute / 60, minute: minute % 60)
        parts.timeZone = .current
        clock.date = try XCTUnwrap(Calendar(identifier: .iso8601).date(from: parts))
        let s = try store(clock: clock, dex: [150, 384, 248, 445, 149, 376].map(graduated)) {
            $0.dungeons.wins[DungeonID.viridianForest.rawValue] = 1
            $0.dungeons.catalog = .new
            $0.inventory = ["fusionCandy": 10]
        }
        s.settleVillainAmbush()
        let ambush = try XCTUnwrap(s.villainAmbushes.first)
        XCTAssertEqual(ambush.item, "fusionCandy")
        XCTAssertEqual(ambush.count, 5)
        XCTAssertTrue([.skull, .star, .missFortunes].contains(ambush.team))
        XCTAssertEqual(s.itemCount(.fusionCandy), 5)
        XCTAssertEqual(s.villainStash(ambush.team)?.items, ["fusionCandy": 5])
    }

    func testTheFusionItemsAreNeverGivenBackByQ99() throws {
        let clock = Clock(at(opening))
        let s = try store(clock: clock) {
            $0.dungeons.stashes = [VillainStash(team: .rocket, items: Dictionary(uniqueKeysWithValues: self.fusionItems.map { ($0.rawValue, 2) }))]
        }
        for kind in fusionItems { XCTAssertEqual(s.itemCount(kind), 0, "\(kind)") }
        XCTAssertEqual(s.villainStash(.rocket)?.items.count, fusionItems.count)
    }

    // MARK: Q99, once, from the opening

    func testTheUniqueItemsStayUntilTheOpeningThenGoBackOnTheFirstPass() throws {
        let clock = Clock(at(eve))
        let url = fileURL()
        let s = try store(at: url, clock: clock) {
            $0.dungeons.stashes = [VillainStash(team: .rocket, items: ["fireStone": 2, "rareEgg": 1])]
        }
        tick(s)
        XCTAssertEqual(s.itemCount(.fireStone), 0)
        XCTAssertEqual(s.villainStash(.rocket)?.items, ["fireStone": 2, "rareEgg": 1])
        XCTAssertNil(s.dungeonProgress.uniqueItemsReturned)

        clock.date = at(opening)
        tick(s)
        XCTAssertEqual(s.itemCount(.fireStone), 2)
        XCTAssertEqual(s.villainStash(.rocket)?.items, ["rareEgg": 1])
        XCTAssertEqual(s.dungeonProgress.uniqueItemsReturned, true)

        s.changeDungeons { $0.stashes[0].items["fireStone"] = 1 }
        tick(s)
        XCTAssertEqual(s.villainStash(.rocket)?.items["fireStone"], 1, "once only")
        XCTAssertEqual(s.itemCount(.fireStone), 2)
    }

    func testAnAppLaunchedAfterTheOpeningReturnsTheUniquesAtOnce() throws {
        let s = try store(clock: Clock(at("2027-01-05T10:00:00+01:00"))) {
            $0.dungeons.stashes = [VillainStash(team: .rocket, items: ["fireStone": 2])]
        }
        XCTAssertEqual(s.itemCount(.fireStone), 2)
        XCTAssertNil(s.villainStash(.rocket))
    }

    // MARK: Saves, either side of the hour

    func testASaveWithAnAmbushAndAnExpeditionReadsBackBeforeAndAfter() throws {
        let strong = [150, 384, 248, 445, 149, 376].map(graduated)
        for iso in [eve, opening] {
            let url = fileURL()
            let clock = Clock(at(iso))
            let first = try store(at: url, clock: clock, dex: strong) {
                $0.dungeons.catalog = .legacy
                $0.dungeons.stashes = [VillainStash(team: .aqua, items: ["rareEgg": 1, "rareCandy": 3])]
                $0.dungeons.ambushes = [VillainAmbush(id: "x", team: .aqua, item: "rareEgg", count: 1, at: clock.date, seed: 7,
                                                      grunts: [262, 319, 342])]
                $0.inventory = ["oranBerry": 3]
            }
            XCTAssertTrue(first.startExpedition(.aquaHideout, team: strong.prefix(iso == eve ? 6 : 4).map(\.id)), iso)
            let before = try XCTUnwrap(first.expedition)
            let again = try store(at: url, clock: clock)
            XCTAssertEqual(again.expedition?.dungeon, .aquaHideout, iso)
            XCTAssertEqual(again.expedition?.floors, before.floors, iso)
            XCTAssertEqual(again.villainAmbushes.map(\.team), [.aqua], iso)
            XCTAssertEqual(again.villainStash(.aqua)?.items, ["rareEgg": 1, "rareCandy": 3], iso)
            XCTAssertTrue(again.isDungeonOpen(.aquaHideout), iso)
        }
    }

    /// Read before the save, the day's roster: a last floor was cut to the other roster's count at each launch.
    func testAHideoutsLastFloorIsKeptAcrossALaunch() throws {
        let strong = [150, 384, 248, 445, 149, 376].map(graduated)
        let url = fileURL()
        let clock = Clock(at(eve))
        let first = try store(at: url, clock: clock, dex: strong) {
            $0.dungeons.catalog = .legacy
            $0.dungeons.stashes = [VillainStash(team: .aqua, items: ["rareEgg": 1])]
        }
        XCTAssertTrue(first.startExpedition(.aquaHideout, team: strong.map(\.id)))
        let last = try XCTUnwrap(first.expedition?.floors)
        first.changeDungeons { $0.expedition?.floor = last }
        first.persist()
        VillainRoster.current = .eleven
        XCTAssertEqual(try store(at: url, clock: clock).expedition?.floor, last)
    }

    /// A theft takes up to twenty of an everyday item: a launch kept three of them for the chase to bring back.
    func testATheftsCountIsKeptAcrossALaunch() throws {
        var st = CompanionState()
        st.dungeons.ambushes = [VillainAmbush(id: "x", team: .skull, item: "rareCandy", count: 12, at: at(eve), seed: 7,
                                              grunts: [262, 319, 342])]
        XCTAssertEqual(SaveTransfer.sanitized(st).dungeons.ambushes.map(\.count), [12])
        st.dungeons.ambushes[0].count = 5_000
        XCTAssertEqual(SaveTransfer.sanitized(st).dungeons.ambushes.map(\.count), [VillainRules.mostTaken])
    }

    func testAnExpeditionInAHideoutSurvivesTheStrokeOfMidnight() throws {
        let strong = [150, 384, 248, 445, 149, 376].map(graduated)
        let clock = Clock(at(eve))
        let s = try store(clock: clock, dex: strong) {
            $0.dungeons.catalog = .legacy
            $0.dungeons.stashes = [VillainStash(team: .aqua, items: ["rareEgg": 1])]
            $0.inventory = ["oranBerry": 3]
        }
        XCTAssertTrue(s.startExpedition(.aquaHideout, team: strong.map(\.id)))
        let before = try XCTUnwrap(s.expedition)
        clock.date = at(opening)
        tick(s)
        XCTAssertEqual(s.expedition?.dungeon, .aquaHideout)
        XCTAssertEqual(s.expedition?.floors, before.floors)
        XCTAssertEqual(s.villainStash(.aqua)?.items, ["rareEgg": 1])
    }
}
