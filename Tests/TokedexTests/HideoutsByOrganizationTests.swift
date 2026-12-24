import XCTest
@testable import Tokedex

/// Ticket 35 (Q86 to Q99): one hideout for each organization of the games, eleven in all.
@MainActor
final class HideoutsByOrganizationTests: XCTestCase {
    override func setUp() { VillainRoster.current = .eleven }

    private final class Clock: @unchecked Sendable { var date: Date; init(_ date: Date) { self.date = date } }

    private func graduated(_ id: Int) -> DexEntry {
        var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: .common,
                             caughtAt: Date(timeIntervalSince1970: 1_790_000_000))
        entry.id = "g\(id)"
        return entry
    }

    private func fileURL() -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("hideouts-\(UUID().uuidString).json")
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return url
    }

    private func store(at url: URL, dex: [DexEntry] = [], clock: Clock = Clock(Date(timeIntervalSince1970: 1_800_000_000)),
                       prepare: ((inout CompanionState) -> Void)? = nil) throws -> CompanionStore {
        if let prepare {
            var st = CompanionState()
            st.installBaselineSet = true
            st.lastDate = "d"
            st.claimedTodayTokensByProvider = ["test": 0]
            st.dex = dex
            st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
            st.wishingPiecesGiven = true
            prepare(&st)
            try JSONEncoder().encode(st).write(to: url)
        }
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { clock.date }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    private var shopArtifact: ItemKind {
        ItemKind.allCases.first { $0.isPassive && !$0.isAchievement && VillainRules.tier(of: $0) == .t4 }!
    }
    private var achievementArtifact: ItemKind {
        ItemKind.allCases.first { $0.isPassive && $0.isAchievement && VillainRules.tier(of: $0) == .t5 }!
    }

    // MARK: Teams, identifiers, tiers

    func testTheFiveTeamsAndTheirHideoutsKeepTheirStoredValuesAndFiveJoin() throws {
        XCTAssertEqual(VillainTeam.allCases.map(\.rawValue),
                       ["skull", "magma", "aqua", "galactic", "rocket", "plasma", "flare", "aether", "macroCosmos", "star", "missFortunes"])
        XCTAssertEqual(VillainTeam.allCases.map { $0.hideoutID.rawValue },
                       ["skullHideout", "magmaHideout", "aquaHideout", "galacticHideout", "rocketHideout",
                        "plasmaHideout", "flareHideout", "aetherHideout", "macroCosmosHideout", "starHideout", "missFortunesHideout"])
        for team in VillainTeam.allCases {
            XCTAssertEqual(DungeonID(rawValue: team.hideoutID.rawValue), team.hideoutID)
            XCTAssertEqual(team.hideoutID.villain, team)
            XCTAssertTrue(DungeonID.allCases.contains(team.hideoutID), "\(team)")
        }
        XCTAssertEqual(try JSONDecoder().decode(VillainTeam.self, from: Data("\"aqua\"".utf8)), .aqua)
    }

    func testTheTiersFollowTheThreat() {
        let expected: [DungeonTier: Set<VillainTeam>] = [
            .t1: [.skull, .star, .missFortunes], .t2: [.magma, .aqua], .t3: [.aether, .macroCosmos],
            .t4: [.galactic, .plasma, .flare], .t5: [.rocket],
        ]
        for tier in DungeonTier.allCases { XCTAssertEqual(Set(VillainTeam.teams(for: tier)), expected[tier], "\(tier)") }
        for team in VillainTeam.allCases { XCTAssertEqual(DungeonCatalog.dungeon(team.hideoutID).tier, team.tier, "\(team)") }
    }

    /// Q88: the team is drawn alike among those of the item's tier, by a stream of its own that moves nothing else.
    func testTheTeamIsDrawnAlikeAmongItsTiersTeams() {
        var random = BattleRandom(seed: 5)
        for tier in DungeonTier.allCases {
            let teams = VillainTeam.teams(for: tier)
            var counts: [VillainTeam: Int] = [:]
            for _ in 0..<8000 { counts[VillainTeam.team(for: tier, random: &random), default: 0] += 1 }
            XCTAssertEqual(Set(counts.keys), Set(teams), "\(tier)")
            for team in teams { XCTAssertEqual(Double(counts[team] ?? 0), 8000 / Double(teams.count), accuracy: 400, "\(team)") }
        }
        var a = VillainRules.random("2026-12-15:team"), b = VillainRules.random("2026-12-15:team")
        XCTAssertEqual(VillainTeam.team(for: .t4, random: &a), VillainTeam.team(for: .t4, random: &b), "the same all day")
    }

    /// Q88, Q89: the day's thief is its tier's draw of the day, whatever the player's catalog.
    func testTheDaysThiefIsItsTiersDrawOfTheDay() throws {
        let day = "2026-11-14"
        let minute = VillainRules.minute(day)
        var parts = DateComponents(year: 2026, month: 11, day: 14, hour: minute / 60, minute: minute % 60)
        parts.timeZone = .current
        let when = try XCTUnwrap(Calendar(identifier: .iso8601).date(from: parts))
        for catalog in [DungeonCatalogKind.legacy, .new] {
            let s = try store(at: fileURL(), dex: [150, 384, 248, 445, 149, 376].map(graduated), clock: Clock(when)) {
                $0.dungeons.wins[DungeonID.viridianForest.rawValue] = 1
                $0.dungeons.catalog = catalog
                $0.inventory = ["rareCandy": 5]
            }
            s.settleVillainAmbush()
            var random = VillainRules.random(day + ":team")
            XCTAssertEqual(s.villainAmbushes.first?.team, VillainTeam.team(for: .t1, random: &random), "\(catalog)")
            XCTAssertTrue([.skull, .star].contains(try XCTUnwrap(s.villainAmbushes.first).team))
        }
    }

    // MARK: Pokémon

    func testTheHideoutCardShowsTheLeadersLegendaryElseTheirAce() {
        let bosses: [VillainTeam: Int] = [
            .skull: 768, .magma: 323, .aqua: 319, .galactic: 461, .rocket: 150, .plasma: 635, .flare: 130,
            .aether: 350, .macroCosmos: 879, .star: 700, .missFortunes: 94,
        ]
        for team in VillainTeam.allCases {
            XCTAssertEqual(DungeonCatalog.dungeon(team.hideoutID).bosses, [bosses[team]!], "\(team)")
            XCTAssertEqual(team.leaderTeam[team.bossIndex], bosses[team], "\(team)")
        }
        XCTAssertEqual(VillainTeam.rocket.leaderForms, [nil, nil, ArmoredMewtwo.form])
        XCTAssertEqual(VillainTeam.rocket.leaderForms[VillainTeam.rocket.bossIndex], ArmoredMewtwo.form)
    }

    func testOnlyGiovanniFightsWithALegendary() {
        for team in VillainTeam.allCases {
            let hasLegendary = team.leaderTeam.contains { SpeciesInfo.all[$0]?.isLegendary ?? false }
            XCTAssertEqual(hasLegendary, team == .rocket, "\(team)")
        }
    }

    func testOnlyGiovannisLegendaryKeepsItsFullHP() {
        for team in VillainTeam.allCases {
            var leaderRandom = BattleRandom(seed: 5), bossRandom = BattleRandom(seed: 5)
            let leader = VillainRules.leaderSpecs(team, tier: team.tier, random: &leaderRandom)
            let full = zip(team.leaderTeam, team.leaderForms).compactMap {
                ExpeditionEngine.bossSpec(ExpeditionBoss(speciesID: $0, form: $1, isShiny: false), tier: team.tier, random: &bossRandom)
            }
            XCTAssertEqual(leader.count, 3, "\(team)")
            for (i, spec) in leader.enumerated() {
                let expected = team == .rocket && spec.speciesID == 150 ? full[i].stats.hp : max(1, full[i].stats.hp * 2 / 3)
                XCTAssertEqual(spec.stats.hp, expected, "\(team) \(spec.speciesID)")
            }
        }
    }

    func testTheirPokemonComeFromTheGames() throws {
        let leaders: [VillainTeam: [Int]] = [
            .skull: [768, 168, 127], .magma: [323, 169, 262], .aqua: [319, 169, 262], .galactic: [461, 430, 169],
            .rocket: [53, 34, 150], .plasma: [635, 563, 625], .flare: [130, 668, 620],
            .aether: [350, 36, 429], .macroCosmos: [879, 589, 601], .star: [700, 197, 134], .missFortunes: [94, 460, 454],
        ]
        for team in VillainTeam.allCases {
            XCTAssertEqual(team.leaderTeam, leaders[team], "\(team)")
            XCTAssertEqual(team.grunts.count, 6, "\(team)")
            XCTAssertEqual(Set(team.grunts).count, 6, "\(team)")
            XCTAssertEqual(Set(team.leaderTeam).count, 3, "\(team)")
            XCTAssertTrue((team.grunts + team.leaderTeam).allSatisfy { SpeciesBattleTable.data(speciesID: $0, form: nil) != nil }, "\(team)")
        }
        XCTAssertEqual(VillainTeam.missFortunes.grunts, [111, 112, 92, 93, 459, 453])
        XCTAssertEqual(VillainTeam.missFortunes.themeTypes, [.ghost, .poison])
        XCTAssertEqual(VillainTeam.missFortunes.leaderForms, [nil, nil, nil])
        XCTAssertEqual(VillainTeam.aqua.leaderTeam, [319, 169, 262], "Archie: Sharpedo, Crobat and Mightyena, no Crawdaunt nor Tentacruel")
        XCTAssertEqual(VillainTeam.rocket.leaderTeam, [53, 34, 150], "Giovanni keeps Persian, Nidoking and Mewtwo, his legendary last")
    }

    // MARK: Q95, the armor

    func testTheArmorComesOnlyFromTheChestOfTheKantoRocketLeader() {
        for team in VillainTeam.allCases {
            let table = VillainRules.leaderChestTable(team)
            XCTAssertEqual(table.reduce(0) { $0 + $1.weight }, 1000, "\(team)")
            XCTAssertEqual(table.contains { $0.drop == .armoredMewtwo }, team == .rocket, "\(team)")
        }
        var random = BattleRandom(seed: 9)
        for team in VillainTeam.allCases where team != .rocket {
            for _ in 0..<2000 { XCTAssertNotEqual(VillainRules.drawLeaderChest(team, armorAllowed: true, random: &random), .armoredMewtwo) }
        }
        var armored = 0
        for _ in 0..<20_000 where VillainRules.drawLeaderChest(.rocket, armorAllowed: true, random: &random) == .armoredMewtwo { armored += 1 }
        XCTAssertEqual(armored, 200, accuracy: 80, "one chest in a hundred at the Kanto hideout")
    }

    // MARK: Q98, portraits

    private func portrait(_ name: String) -> VillainPortrait? { VillainTeam.portraits[name] }

    func testEveryTeamHasItsDrawnPortraits() throws {
        for team in VillainTeam.allCases {
            for name in [team.leaderPortrait] + (UInt64(0)..<12).map({ team.gruntPortrait(seed: $0) }) {
                let drawn = try XCTUnwrap(portrait(name), name)
                XCTAssertNotNil(URL(string: drawn.url), name)
                XCTAssertFalse(drawn.url.contains("Masters"), name)
            }
        }
        XCTAssertTrue(portrait(VillainTeam.macroCosmos.gruntPortrait(seed: 0))?.url.hasSuffix("-Olivia.png") == true, "Oleana")
        XCTAssertTrue(portrait(VillainTeam.star.leaderPortrait)?.url.hasSuffix("-Noa.png") == true, "Penny")
        XCTAssertTrue(portrait(VillainTeam.missFortunes.leaderPortrait)?.url.hasSuffix("/Jara.png") == true, "Charm")
    }

    func testDrawnPortraitsAreNotReadFromTheRendersAlreadyOnDisk() {
        for team in ["rocket", "aqua", "magma", "galactic", "skull"] {
            XCTAssertNil(portrait("villain-\(team)-leader"), team)
            XCTAssertNil(portrait("villain-\(team)-grunt"), team)
        }
    }

    func testEveryPortraitsCropStaysInItsPicture() {
        for (name, drawn) in VillainTeam.portraits {
            guard let crop = drawn.crop else { continue }
            XCTAssertGreaterThanOrEqual(crop.x, 0, name)
            XCTAssertGreaterThanOrEqual(crop.y, 0, name)
            XCTAssertGreaterThan(crop.width, 0.3, name)
            XCTAssertLessThanOrEqual(crop.x + crop.width, 1, name)
            XCTAssertLessThan(crop.y, 0.3, name)
        }
    }

    func testACropKeepsOneFigureDownToThePicturesBottom() throws {
        let context = try XCTUnwrap(CGContext(data: nil, width: 100, height: 200, bitsPerComponent: 8, bytesPerRow: 0,
                                              space: CGColorSpaceCreateDeviceRGB(),
                                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: 100, height: 200))
        context.setFillColor(CGColor(red: 0, green: 0, blue: 1, alpha: 1))
        context.fill(CGRect(x: 60, y: 0, width: 30, height: 150))
        let picture = try XCTUnwrap(NSBitmapImageRep(cgImage: XCTUnwrap(context.makeImage())).representation(using: .png, properties: [:]))

        let cropped = try XCTUnwrap(SpriteStore.cropped(picture, to: PortraitCrop(x: 0.6, y: 0.25, width: 0.3)))

        let bitmap = try XCTUnwrap(NSBitmapImageRep(data: cropped))
        XCTAssertEqual([bitmap.pixelsWide, bitmap.pixelsHigh], [30, 150])
        for (x, y) in [(0, 0), (29, 0), (0, 149), (29, 149)] {
            let color = try XCTUnwrap(bitmap.colorAt(x: x, y: y))
            XCTAssertGreaterThan(color.blueComponent, 0.9, "\(x),\(y)")
            XCTAssertLessThan(color.redComponent, 0.2, "\(x),\(y)")
        }
        XCTAssertNil(SpriteStore.cropped(Data([1, 2, 3]), to: PortraitCrop(x: 0, y: 0, width: 1)))
    }

    func testMissFortunesGruntIsCloverOrCoinChosenByTheAmbushsSeed() {
        let urls = (UInt64(0)..<2).map { portrait(VillainTeam.missFortunes.gruntPortrait(seed: $0))?.url }
        XCTAssertEqual(Set(urls).count, 2)
        XCTAssertTrue(urls[0]?.hasSuffix("/Zarza.png") == true, "Clover")
        XCTAssertTrue(urls[1]?.hasSuffix("/Ortiga.png") == true, "Coin")
        for seed: UInt64 in [3, 99, 123_456_789] {
            XCTAssertEqual(VillainTeam.missFortunes.gruntPortrait(seed: seed), VillainTeam.missFortunes.gruntPortrait(seed: seed + 2))
        }
    }

    func testTeamStarsGruntIsOneOfItsFiveBossesChosenByTheAmbushsSeed() {
        let urls = (UInt64(0)..<5).map { portrait(VillainTeam.star.gruntPortrait(seed: $0))?.url }
        XCTAssertEqual(Set(urls).count, 5)
        for seed: UInt64 in [3, 99, 123_456_789] {
            XCTAssertEqual(VillainTeam.star.gruntPortrait(seed: seed), VillainTeam.star.gruntPortrait(seed: seed), "stable")
            XCTAssertEqual(VillainTeam.star.gruntPortrait(seed: seed), VillainTeam.star.gruntPortrait(seed: seed + 5))
        }
        let ambush = VillainAmbush(id: "x", team: .star, item: "rareCandy", count: 1, at: Date(), seed: 8, grunts: [228, 198, 734])
        XCTAssertEqual(ambush.gruntPortrait, VillainTeam.star.gruntPortrait(seed: 8))
        XCTAssertEqual(VillainTeam.skull.gruntPortrait(seed: 8), "villain-art-skull-grunt")
    }

    // MARK: Q96, names

    private typealias Words = (ko: String, en: String, ja: String, es: String, fr: String, pt: String, de: String, ru: String)

    private func eight(_ w: Words) -> [AppLanguage: String] {
        [.ko: w.ko, .en: w.en, .ja: w.ja, .es: w.es, .fr: w.fr, .pt: w.pt, .de: w.de, .ru: w.ru]
    }

    func testHideoutsCarryTheirPlacesNameInEveryLanguage() {
        let names: [VillainTeam: Words] = [
            .skull: ("수상한 저택", "Shady House", "いかがわしきやしき", "Mansión Misteriosa", "Manoir Chelou", "Shady House", "Lottervilla", "Shady House"),
            .magma: ("마그마단아지트", "Team Magma Hideout", "マグマだんアジト", "Guarida Magma", "Planque Magma", "Team Magma Hideout",
                     "Team Magmas Versteck", "Team Magma Hideout"),
            .aqua: ("아쿠아단아지트", "Team Aqua Hideout", "アクアだんアジト", "Guarida Aqua", "Planque Aqua", "Esconderijo da Equipe Aqua",
                    "Team Aquas Versteck", "Team Aqua Hideout"),
            .galactic: ("갤럭시단아지트", "Team Galactic HQ", "ギンガだんアジト", "Base del Equipo Galaxia", "Centre Galaxie de Voilaroc",
                        "Team Galactic HQ", "Team Galaktik-Hauptquartier", "Team Galactic HQ"),
            .rocket: ("로켓단 본부", "Team Rocket HQ", "ロケットだんアジト", "Cuartel General del Team Rocket", "QG de la Team Rocket",
                      "QG da Equipe Rocket", "Team-Rocket-Hauptquartier", "Team Rocket HQ"),
            .plasma: ("N의 성", "N's Castle", "Nのしろ", "Palacio de N", "Palais de N", "Castelo do N", "Schloss von N", "N's Castle"),
            .flare: ("플라드리 래버러토리", "Lysandre Labs", "フラダリラボ", "Laboratorios Lysson", "Labos Lysandre", "Laboratórios Lysandre",
                     "Labor von Flordelis", "Lysandre Labs"),
            .aether: ("에테르파라다이스", "Aether Paradise", "エーテルパラダイス", "Paraíso Æther", "Paradis Æther", "Paraíso Aether",
                      "Æther-Paradies", "Элизиум Этер"),
            .macroCosmos: ("로즈타워", "Rose Tower", "ローズタワー", "Torre Rose", "Shehroz Tower", "Torre Rossi", "Rose Tower", "Rose Tower"),
            .star: ("스타단 아지트", "Team Star Hideout", "スター団のアジト", "Guarida: Team Star", "Repaire de la Team Star",
                    "Esconderijo: Equipe Star", "Versteck: Team Star", "Логово: Team Star"),
            .missFortunes: ("송죽매 캠프", "Miss Fortunes Camp", "ショウチクバイのキャンプ", "Campamento: Tres Malezas", "Camp des Détroussœurs",
                            "Acampamento: Irmãs Infortúnio", "Lager: Unbeugsamen Drei", "Лагерь: Miss Fortunes"),
        ]
        XCTAssertEqual(Set(names.keys), Set(VillainTeam.allCases))
        for (team, words) in names {
            for (language, expected) in eight(words) {
                let l = L(language)
                XCTAssertEqual(l.villainHideoutName(team), expected, "\(team) \(language)")
                XCTAssertEqual(l.dungeonName(team.hideoutID), expected, "\(team) \(language)")
            }
        }
    }

    func testTheWhatsNewOfTheOpeningAnnouncesTheElevenHideouts() throws {
        let day = try XCTUnwrap(Changelog.days.first { $0.date == "2027-01-01" })
        let entry = try XCTUnwrap(day.entries.first { $0.id == "2027-01-01-villain-hideouts" })
        let texts = AppLanguage.allCases.map { entry.text(L($0)) }
        XCTAssertEqual(Set(texts).count, AppLanguage.allCases.count)
        XCTAssertTrue(entry.text(L(.fr)).hasPrefix("Les Teams de méchants passent de cinq à onze"))
        XCTAssertTrue(entry.text(L(.fr)).contains("la Team Star et les Détroussœurs rejoignent les autres"))
        for text in texts { XCTAssertFalse(["Johto", "Джото", "ジョウト", "성도", "Kanto", "Канто", "カントー", "관동"].contains { text.contains($0) }, text) }
        XCTAssertTrue(entry.text(L(.fr)).contains("revient dans ton Sac"))
        XCTAssertTrue(entry.text(L(.fr)).contains("Les objets de fusion peuvent maintenant être volés eux aussi."))
    }

    func testTheOfficialArtIsAnnouncedBeforeTheOpening() throws {
        let day = try XCTUnwrap(Changelog.days.first { $0.entries.contains { $0.id.hasSuffix("-villains-official-art") } })
        XCTAssertLessThan(day.date, "2027-01-01")
    }

    func testNoTwoHideoutsShareANameInAnyLanguage() {
        for language in AppLanguage.allCases {
            let names = VillainTeam.allCases.map(L(language).villainHideoutName)
            XCTAssertEqual(Set(names).count, names.count, "\(language): \(names)")
        }
    }

    func testTeamsAndLeadersAreNamedInEveryLanguage() {
        let teams: [VillainTeam: Words] = [
            .plasma: ("플라스마단", "Team Plasma", "プラズマ団", "Equipo Plasma", "Team Plasma", "Equipe Plasma", "Team Plasma", "Команда Плазма"),
            .flare: ("플레어단", "Team Flare", "フレア団", "Team Flare", "Team Flare", "Equipe Flare", "Team Flare", "Команда Пламя"),
            .aether: ("에테르재단", "Aether Foundation", "エーテル財団", "Fundación Æther", "Fondation Æther", "Fundação Aether",
                      "Æther Foundation", "Фонд Этер"),
            .macroCosmos: ("매크로코스모스", "Macro Cosmos", "マクロコスモス", "Macrocosmos", "Macro Cosmos", "Macro Cosmos", "Macro Cosmos",
                           "Macro Cosmos"),
            .star: ("스타단", "Team Star", "スター団", "Team Star", "Team Star", "Equipe Star", "Team Star", "Team Star"),
            .missFortunes: ("송죽매", "Miss Fortunes", "ショウチクバイ", "Tres Malezas", "Détroussœurs", "Irmãs Infortúnio", "Unbeugsamen Drei",
                            "Miss Fortunes"),
        ]
        let leaders: [VillainTeam: Words] = [
            .plasma: ("게치스", "Ghetsis", "ゲーチス", "Ghechis", "Ghetis", "Ghetsis", "G-Cis", "Гетсис"),
            .flare: ("플라드리", "Lysandre", "フラダリ", "Lysson", "Lysandre", "Lysandre", "Flordelis", "Лисандр"),
            .aether: ("루자미네", "Lusamine", "ルザミーネ", "Samina", "Elsa-Mina", "Samina", "Samantha", "Лузамин"),
            .macroCosmos: ("로즈", "Rose", "ローズ", "Rose", "Shehroz", "Rossi", "Rose", "Роуз"),
            .star: ("Cassiopeia", "Cassiopeia", "カシオペア", "Casiopea", "Cassiopée", "Cassiopeia", "Cassiopeia", "Cassiopeia"),
            .missFortunes: ("송희", "Charm", "オマツ", "Jara", "Constance", "Charm", "Distia", "Charm"),
        ]
        for (team, words) in teams {
            for (language, expected) in eight(words) { XCTAssertEqual(L(language).villainTeamName(team), expected, "\(team) \(language)") }
        }
        for (team, words) in leaders {
            for (language, expected) in eight(words) { XCTAssertEqual(L(language).villainLeaderName(team), expected, "\(team) \(language)") }
        }
    }

    func testTheNewHideoutsAndTheirLinesReadRightInEveryLanguage() {
        for language in AppLanguage.allCases {
            let l = L(language)
            for team in VillainTeam.allCases {
                for text in [l.villainTeamName(team), l.villainLeaderName(team), l.villainHideoutName(team), l.villainAmbushTitle(team),
                             l.villainStoleLine(team, item: "X"), l.villainBeaten(team, item: "X"), l.villainGotAway(team, item: "X"),
                             l.villainWaitsAtTheEnd(team)] {
                    XCTAssertFalse(text.isEmpty, "\(team) \(language)")
                    XCTAssertFalse(text.contains { "\u{2014}\u{2013}\u{00AB}\u{00BB}\"".contains($0) }, "\(language): \(text)")
                }
            }
        }
        XCTAssertEqual(L(.fr).villainAmbushTitle(.aether), "Vol : Fondation Æther !")
        XCTAssertEqual(L(.fr).villainWaitsAtTheEnd(.plasma), "Ghetis t'attend au bout avec trois Pokémon.")
        XCTAssertEqual(L(.en).villainWaitsAtTheEnd(.star), "Cassiopeia waits at the end with three Pokémon.")
    }

    func testThePluralGroupReadsRightWhereTheVerbAgrees() {
        let fr = L(.fr), en = L(.en), es = L(.es), pt = L(.pt), de = L(.de), ru = L(.ru)
        XCTAssertEqual(fr.villainAmbushTitle(.missFortunes), "Vol : Détroussœurs !")
        XCTAssertEqual(fr.villainBeaten(.missFortunes, item: "X"), "Les Détroussœurs s'envolent vers d'autres cieux ! Tu as récupéré : X.")
        XCTAssertEqual(fr.villainGotAway(.missFortunes, item: "X"),
                       "Les Détroussœurs se sont enfuies avec : X. Reprends-le dans leur repaire, onglet Donjons.")
        XCTAssertEqual(fr.villainWaitsAtTheEnd(.missFortunes), "Constance t'attend au bout avec trois Pokémon.")
        XCTAssertEqual(en.villainBeaten(.missFortunes, item: "X"), "Miss Fortunes are blasting off again! You got back: X.")
        XCTAssertEqual(en.villainGotAway(.missFortunes, item: "X"), "Miss Fortunes got away with: X. Take it back at their hideout, in Dungeons.")
        XCTAssertEqual(es.villainBeaten(.missFortunes, item: "X"), "¡Tres Malezas salen volando otra vez! Has recuperado: X.")
        XCTAssertEqual(es.villainGotAway(.missFortunes, item: "X"), "Tres Malezas han escapado con: X. Recupéralo en su guarida, en Mazmorras.")
        XCTAssertEqual(pt.villainBeaten(.missFortunes, item: "X"), "Irmãs Infortúnio decolando outra vez! Você recuperou: X.")
        XCTAssertEqual(pt.villainGotAway(.missFortunes, item: "X"), "Irmãs Infortúnio fugiram com: X. Recupere no esconderijo, em Masmorras.")
        XCTAssertEqual(de.villainBeaten(.missFortunes, item: "X"), "Unbeugsamen Drei fliegen davon! Zurückgeholt: X.")
        XCTAssertEqual(de.villainGotAway(.missFortunes, item: "X"),
                       "Unbeugsamen Drei sind damit entkommen: X. Hol es dir in ihrem Versteck zurück, unter Dungeons.")
        XCTAssertEqual(ru.villainBeaten(.missFortunes, item: "X"), "Miss Fortunes улетают прочь! Вы вернули: X.")
        XCTAssertEqual(ru.villainGotAway(.missFortunes, item: "X"), "Miss Fortunes скрылись с добычей: X. Верните её в логове, во вкладке подземелий.")
        XCTAssertEqual(en.villainWaitsAtTheEnd(.missFortunes), "Charm waits at the end with three Pokémon.")
    }

    // MARK: Icons

    func testEveryHideoutHasItsOwnIcon() throws {
        var seen: [Data] = []
        for team in VillainTeam.allCases {
            let image = try XCTUnwrap(DungeonSprites.hideoutImage(team), "\(team)")
            XCTAssertNotNil(DungeonSprites.trimmedHideoutImage(team), "\(team)")
            let data = try XCTUnwrap(NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]))
            XCTAssertFalse(seen.contains(data), "\(team) drawn as another")
            seen.append(data)
        }
        XCTAssertEqual(seen.count, 11)
    }

    // MARK: Saves

    func testASaveFromBeforeReadsBackWithItsTheftsAndItsExpedition() throws {
        let url = fileURL()
        let clock = Clock(Date(timeIntervalSince1970: 1_800_000_000))
        let strong = [150, 384, 248, 445, 149, 376].map(graduated)
        let first = try store(at: url, dex: strong, clock: clock) {
            $0.dungeons.catalog = .legacy
            $0.dungeons.stashes = [VillainStash(team: .aqua, items: ["rareEgg": 1, "rareCandy": 3])]
            $0.dungeons.ambushes = [VillainAmbush(id: "x", team: .aqua, item: "rareEgg", count: 1, at: clock.date, seed: 7,
                                                  grunts: [262, 319, 342])]
            $0.inventory = ["oranBerry": 3]
        }
        XCTAssertTrue(first.startExpedition(.aquaHideout, team: strong.prefix(4).map(\.id)))
        let before = try XCTUnwrap(first.expedition)
        let again = try store(at: url, clock: clock)
        XCTAssertEqual(again.expedition?.dungeon, .aquaHideout)
        XCTAssertEqual(again.expedition?.floors, before.floors)
        XCTAssertEqual(again.villainAmbushes.map(\.team), [.aqua])
        XCTAssertEqual(again.villainAmbushes.first?.grunts, [262, 319, 342])
        XCTAssertEqual(again.villainStash(.aqua)?.items, ["rareEgg": 1, "rareCandy": 3])
        XCTAssertTrue(again.isDungeonOpen(.aquaHideout))
    }

    func testTheNewHideoutsOpenWhateverTheCatalog() throws {
        for catalog in [DungeonCatalogKind.legacy, .new] {
            let s = try store(at: fileURL()) {
                $0.dungeons.catalog = catalog
                $0.dungeons.stashes = VillainTeam.allCases.map { VillainStash(team: $0, items: ["rareCandy": 1]) }
            }
            for team in VillainTeam.allCases {
                XCTAssertTrue(s.isDungeonOpen(team.hideoutID), "\(team) \(catalog)")
                XCTAssertTrue(s.showsInCatalog(team.hideoutID), "\(team) \(catalog)")
            }
        }
    }

    // MARK: Q97, Q99, what comes back to the Bag

    private let theUnique: [(ItemKind, Int)] = [(.fireStone, 2), (.newYearEgg, 1), (.birthdayEgg, 1), (.fossilEgg, 1), (.typeNullEgg, 1)]

    func testTheUniqueItemsInAHideoutGoBackToTheBagOnce() throws {
        let url = fileURL()
        let clock = Clock(Date(timeIntervalSince1970: 1_800_000_000))
        let shop = shopArtifact, achievement = achievementArtifact
        var items: [String: Int] = ["rareCandy": 3, "masterBall": 1, "rareEgg": 1, shop.rawValue: 1, achievement.rawValue: 1]
        for (kind, count) in theUnique { items[kind.rawValue] = count }
        let s = try store(at: url, clock: clock) {
            $0.dungeons.stashes = [VillainStash(team: .rocket, items: items), VillainStash(team: .skull, items: [ItemKind.leafStone.rawValue: 1])]
            $0.dungeons.ambushes = [
                VillainAmbush(id: "stone", team: .skull, item: "leafStone", count: 1, at: clock.date, seed: 1, grunts: [758, 748, 42]),
                VillainAmbush(id: "ball", team: .rocket, item: "masterBall", count: 1, at: clock.date, seed: 2, grunts: [20, 24, 42]),
            ]
        }
        for (kind, count) in theUnique { XCTAssertEqual(s.itemCount(kind), count, "\(kind)") }
        XCTAssertEqual(s.itemCount(shop), 1)
        XCTAssertEqual(s.itemCount(achievement), 1)
        XCTAssertEqual(s.itemCount(.leafStone), 1)
        XCTAssertEqual(s.villainStash(.rocket)?.items, ["rareCandy": 3, "masterBall": 1, "rareEgg": 1], "the rest stays at the hideout")
        XCTAssertNil(s.villainStash(.skull), "nothing left, the hideout closes")
        XCTAssertFalse(s.isDungeonOpen(.skullHideout))
        XCTAssertEqual(s.villainAmbushes.map(\.id), ["ball"], "the theft of what came back is settled")

        s.changeDungeons { $0.stashes[0].items[shop.rawValue] = 1 }
        s.returnUniqueItemsFromHideouts()
        s.persist()
        XCTAssertEqual(s.villainStash(.rocket)?.items[shop.rawValue], 1, "stolen again, it stays at the hideout")
        let reloaded = try store(at: url, clock: clock)
        XCTAssertEqual(reloaded.itemCount(shop), 1, "the Bag and the mark were saved")
        XCTAssertEqual(reloaded.villainStash(.rocket)?.items[shop.rawValue], 1)
    }

    func testAnUpdatedSaveIsNotReadAgainAndAFreshOneIsMarked() throws {
        let fresh = try store(at: fileURL())
        XCTAssertEqual(fresh.dungeonProgress.uniqueItemsReturned, true)
        let url = fileURL()
        let s = try store(at: url) { $0.dungeons.uniqueItemsReturned = true; $0.dungeons.stashes = [VillainStash(team: .rocket, items: ["fireStone": 2])] }
        XCTAssertEqual(s.villainStash(.rocket)?.items, ["fireStone": 2])
        XCTAssertEqual(s.itemCount(.fireStone), 0)
    }
}
