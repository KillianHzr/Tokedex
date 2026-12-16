import XCTest
@testable import Tokedex

/// The forms that change a Pokémon's type outside a battle (Arceus's Plates, Silvally's Memories, Rotom's appliances...)
/// are chosen on the team screen like a battle form, and "Compose for me" weighs each one (the owner, 2026-12-16:
/// "tous les pokémon qui ont ce genre de formes qui donnent un nouveau type doivent permettre d'être choisis selon leur
/// forme et pareil dans la compo auto").
@MainActor
final class TypeFormTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_790_000_000)

    private func graduated(_ id: Int, form: String? = nil, rarity: Rarity = .common, key: String? = nil) -> DexEntry {
        var entry = DexEntry(baseID: SpeciesInfo.baseID(of: id), finalID: id, chainOrder: [id], rarity: rarity, caughtAt: now)
        entry.id = key ?? "e\(id)"
        entry.form = form.map { PokemonForm($0) }
        return entry
    }

    private func store(dex: [DexEntry], claimed: Set<String> = [],
                       prepare: (inout CompanionState) -> Void = { _ in }) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.lastDate = "d"
        st.claimedTodayTokensByProvider = ["test": 0]
        st.dex = dex
        st.claimedAchievements = claimed
        st.active = MonState(baseID: 16, pathIDs: [16, 17, 18], stageIndex: 0, usedAtStage: 0, rarity: .common, totalForms: 3)
        st.dungeons.villainDay = DungeonProgress.challengePeriod(.daily, at: now)
        prepare(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("typeform-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { self.now }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    private func plates(_ types: [PokemonType]) -> Set<String> { Set(types.map { "\($0.badgeItem.rawValue)@x" }) }

    private func forms(_ names: String...) -> [PokemonForm] { names.map { PokemonForm($0) } }

    /// An Arceus whose Plates are claimed fights in each of those forms, with that form's types, not Normal.
    func testAnArceusFightsInItsPlateForms() throws {
        let s = try store(dex: [graduated(493, rarity: .legendary)], claimed: plates([.fire, .water]))
        let arceus = try XCTUnwrap(s.state.dex.first)
        XCTAssertEqual(s.typeForms(for: arceus), forms("fire", "water"), "the Normal form it hatched in is its usual one")
        XCTAssertNil(s.typeFormChoice(for: arceus))
        XCTAssertEqual(try XCTUnwrap(s.dungeonCandidates.first).form, PokemonForm("normal"))

        XCTAssertTrue(s.setTypeForm(PokemonForm("fire"), for: arceus.id))
        let shown = try XCTUnwrap(s.dungeonCandidates.first)
        XCTAssertEqual(shown.form, PokemonForm("fire"))
        XCTAssertEqual(try XCTUnwrap(DungeonTeamBuilder.spec(for: shown)).types, [.fire], "Judgment follows its first type")
        XCTAssertEqual(s.state.dex.first?.form, PokemonForm("normal"), "the Pokédex entry itself is never touched")

        XCTAssertFalse(s.setTypeForm(PokemonForm("dragon"), for: arceus.id), "a Plate it does not have")
        XCTAssertTrue(s.setTypeForm(nil, for: arceus.id))
        XCTAssertEqual(try XCTUnwrap(s.dungeonCandidates.first).form, PokemonForm("normal"), "back to its usual form")
    }

    /// Any form of the species in the Pokédex counts, an individual's own hatched form excepted.
    func testARotomTakesTheFormsOfThePokedex() throws {
        let plain = graduated(479, key: "plain"), wash = graduated(479, form: "wash", key: "wash")
        let heat = graduated(479, form: "heat", key: "heat")
        let s = try store(dex: [plain, wash, heat])
        XCTAssertEqual(s.typeForms(for: plain), forms("heat", "wash"))
        XCTAssertEqual(s.typeForms(for: wash), forms("normal", "heat"), "its own Wash form is its usual one")
        XCTAssertTrue(s.setTypeForm(PokemonForm("heat"), for: "wash"))
        // Its usual form is read from the Pokédex, not from the form it is shown in.
        XCTAssertEqual(s.typeForms(for: try XCTUnwrap(s.dungeonCandidates.first { $0.id == "wash" })), forms("normal", "heat"))
        XCTAssertEqual(s.dungeonCandidates.first { $0.id == "wash" }?.form, PokemonForm("heat"))
    }

    /// Regional forms and fixed ones are other individuals, not forms to change into.
    func testRegionalAndFixedFormsAreLeftOut() throws {
        let kanto = graduated(38, key: "kanto"), alola = graduated(38, form: "alola", key: "alola")
        let s = try store(dex: [kanto, alola])
        XCTAssertEqual(s.typeForms(for: kanto), [])
        XCTAssertFalse(s.setTypeForm(PokemonForm("alola"), for: "kanto"))
        // Necrozma's Ultra form is a transformation in battle.
        let necrozma = graduated(800, rarity: .legendary, key: "n")
        let ultra = try store(dex: [necrozma, graduated(800, form: "dusk", rarity: .legendary, key: "d"),
                                    graduated(800, form: "ultra", rarity: .legendary, key: "u")])
        XCTAssertEqual(ultra.typeForms(for: necrozma), forms("dusk"))
    }

    /// A save from before reads with no choice, and a form it does not know is left unread.
    func testTheChoiceReadsLeniently() throws {
        let old = try JSONDecoder().decode(DungeonProgress.self, from: Data(#"{"battleFormChoice":{"e6":"mega-x"}}"#.utf8))
        XCTAssertEqual(old.typeFormChoice, [:])
        let odd = try JSONDecoder().decode(DungeonProgress.self, from: Data(#"{"typeFormChoice":["not","a","map"]}"#.utf8))
        XCTAssertEqual(odd.typeFormChoice, [:])
        var progress = DungeonProgress()
        progress.typeFormChoice = ["e493": "fire"]
        let back = try JSONDecoder().decode(DungeonProgress.self, from: JSONEncoder().encode(progress))
        XCTAssertEqual(back.typeFormChoice, ["e493": "fire"])
    }

    /// The transfer drops a choice that names no form of a switchable species.
    func testTheTransferKeepsOnlyKnownTypeForms() throws {
        var state = CompanionState()
        state.dungeons.typeFormChoice = ["e493": "fire", "e479": "wash", "e1": "not-a-form"]
        XCTAssertEqual(SaveTransfer.sanitized(state).dungeons.typeFormChoice, ["e493": "fire", "e479": "wash"])
    }

    /// Choosing a form of one kind puts the other aside.
    func testChoosingOneKindClearsTheOther() throws {
        let s = try store(dex: [graduated(479, key: "r"), graduated(479, form: "wash", key: "w"), graduated(6)]) {
            $0.dungeons.battleFormChoice["r"] = "mega-x"   // stale: no battle form of Rotom exists
            $0.dungeons.typeFormChoice["e6"] = "wash"
            $0.dungeons.battleForms = ["6-mega-x"]
        }
        XCTAssertTrue(s.setTypeForm(PokemonForm("wash"), for: "r"))
        XCTAssertNil(s.dungeonProgress.battleFormChoice["r"])
        let mega = try XCTUnwrap(s.wonBattleForms(speciesID: 6).first)
        XCTAssertTrue(s.setBattleForm(mega, for: "e6"))
        XCTAssertNil(s.dungeonProgress.typeFormChoice["e6"])
        XCTAssertEqual(s.dungeonCandidates.first { $0.id == "e6" }?.form, mega.form)
    }

    /// "Compose for me" weighs the usual form and each form of the Pokédex, and keeps the one it chose.
    func testComposeWeighsAndKeepsTheTypeForms() throws {
        let s = try store(dex: [graduated(493, rarity: .legendary)], claimed: plates([.fire, .water]))
        let variants = s.composeForms(.mtMoon).filter { $0.candidate.entryID == "e493" }
        XCTAssertEqual(variants.map(\.spec.form), [PokemonForm("normal"), PokemonForm("fire"), PokemonForm("water")])
        XCTAssertEqual(variants.map(\.spec.types), [[.normal], [.fire], [.water]])

        let water = try XCTUnwrap(variants.last)
        s.wearForms(of: [ExpeditionMember(entryID: "e493", spec: water.spec)])
        XCTAssertEqual(s.typeFormChoice(for: try XCTUnwrap(s.state.dex.first)), PokemonForm("water"))
        XCTAssertEqual(s.dungeonCandidates.first?.form, PokemonForm("water"))
        let usual = try XCTUnwrap(variants.first)
        s.wearForms(of: [ExpeditionMember(entryID: "e493", spec: usual.spec)])
        XCTAssertNil(s.dungeonProgress.typeFormChoice["e493"], "the usual form taken back")
    }

    /// A form with its own abilities does not keep the profile's ability when the form does not have it.
    func testAFormFightsWithItsOwnAbility() throws {
        var ogerpon = graduated(1017, rarity: .legendary)
        var profile = PokemonProfile.generate(seed: 1)
        profile.abilityName = "no-such-ability"
        ogerpon.profile = profile
        let s = try store(dex: [ogerpon, graduated(1017, form: "wellspring", rarity: .legendary, key: "w")])
        XCTAssertTrue(s.setTypeForm(PokemonForm("wellspring"), for: ogerpon.id))
        let shown = try XCTUnwrap(s.dungeonCandidates.first { $0.id == ogerpon.id })
        let spec = try XCTUnwrap(DungeonTeamBuilder.spec(for: shown))
        let data = try XCTUnwrap(SpeciesBattleTable.data(speciesID: 1017, form: PokemonForm("wellspring")))
        XCTAssertEqual(spec.ability, data.abilities.first?.slug)
        XCTAssertEqual(spec.types, [.grass, .water])
    }

    /// Oak's advice sets battle forms only: it weighs a type form the player chose, and no other.
    func testOaksSearchKeepsTheChosenTypeFormOnly() throws {
        let s = try store(dex: [graduated(493, rarity: .legendary)], claimed: plates([.fire, .water])) {
            $0.dungeons.typeFormChoice["e493"] = "water"
        }
        let variants = s.composeForms(.mtMoon, typeForms: false).filter { $0.candidate.entryID == "e493" }
        XCTAssertEqual(variants.map(\.spec.form), [PokemonForm("water")])
    }

    /// [Review 2026-12-16] An Arceus's 18 forms share their stats: they must not fill the bench the search swaps from.
    func testOnePokemonsFormsDoNotFloodTheBench() throws {
        func item(_ id: Int, _ key: String, form: String? = nil) throws -> (candidate: DungeonCandidate, spec: BattlerSpec) {
            let form = form.map { PokemonForm($0) }
            let spec = try XCTUnwrap(BattlerSpec.make(id: key, speciesID: id, form: form, level: 100))
            return (DungeonCandidate(entryID: key, speciesID: id, baseID: SpeciesInfo.baseID(of: id), form: form,
                                     rarity: .common, isShiny: false), spec)
        }
        let arceus = try PokemonForm.forms(speciesID: 493).map { try item(493, "arceus", form: $0.rawValue) }
        XCTAssertEqual(arceus.count, 18)
        let others = try [150, 249, 384, 483, 484, 487, 643, 644, 646, 716, 717, 6, 9, 3].map { try item($0, "e\($0)") }
        let start = DungeonTeamBuilder.searchStart(arceus + others, dungeon: DungeonCatalog.dungeon(.mtMoon), size: 3, rules: [])
        let benched = start.bench.map(\.candidate.entryID)
        XCTAssertGreaterThanOrEqual(Set(benched).subtracting(["arceus"]).count, 10, "the others are on the bench")
        XCTAssertLessThanOrEqual(benched.filter { $0 == "arceus" }.count, 6, "a few of its forms, not all")
    }

    /// [Review 2026-12-16] A loop chosen for Calyrex's Ice Rider does not carry its Glacial Lance into the Shadow form.
    func testAFormSpecificMoveDoesNotFollowIntoAnotherForm() throws {
        let ice = try XCTUnwrap(SpeciesBattleTable.data(speciesID: 898, form: PokemonForm("ice")))
        let shadow = try XCTUnwrap(SpeciesBattleTable.data(speciesID: 898, form: PokemonForm("shadow")))
        let onlyIce = try XCTUnwrap(ice.pool.first { !shadow.pool.contains($0) && MoveTable.move($0) != nil }, "an Ice-only move")
        let shared = try XCTUnwrap(shadow.pool.first { ice.pool.contains($0) && MoveTable.move($0) != nil })
        XCTAssertTrue(DungeonTeamBuilder.foreignFormMoves(speciesID: 898, form: PokemonForm("shadow")).contains(onlyIce))
        XCTAssertFalse(DungeonTeamBuilder.foreignFormMoves(speciesID: 898, form: PokemonForm("ice")).contains(onlyIce))
        XCTAssertEqual(DungeonTeamBuilder.foreignFormMoves(speciesID: 493, form: PokemonForm("fire")), [], "shared pool")
        XCTAssertEqual(DungeonTeamBuilder.foreignFormMoves(speciesID: 6, form: nil), [], "not a type-form species")
        var rider = graduated(898, form: "shadow", rarity: .legendary)
        rider.profile = PokemonProfile.generate(seed: 3)
        XCTAssertEqual(try XCTUnwrap(DungeonTeamBuilder.spec(for: rider, loop: [onlyIce, shared])).moves, [shared])
        rider.form = PokemonForm("ice")
        XCTAssertEqual(try XCTUnwrap(DungeonTeamBuilder.spec(for: rider, loop: [onlyIce, shared])).moves, [onlyIce, shared])
        rider.form = PokemonForm("shadow")
        let refilled = try XCTUnwrap(DungeonTeamBuilder.spec(for: rider, loop: [onlyIce]))
        XCTAssertFalse(refilled.moves.contains(onlyIce), "an empty loop is suggested again")
        XCTAssertFalse(refilled.moves.isEmpty)
    }

    /// [Review 2026-12-16] "Compose for me" weighed the Pokédex's entries only: a graduated fusion, a candidate all the
    /// same, was dropped and never picked.
    func testComposeWeighsTheGraduatedFusions() throws {
        let key = FusionKey(head: 150, body: 149)
        let fusion = GraduatedFusion(id: GraduatedFusion.idPrefix + "t", key: key, isShiny: false, rarity: .rare, nature: .modest,
                                     profile: PokemonProfile.generate(seed: 5), caughtAt: now)
        let s = try store(dex: [graduated(493, rarity: .legendary), graduated(6)]) { $0.graduatedFusions = [fusion] }
        XCTAssertTrue(s.dungeonCandidates.contains { $0.id == fusion.id }, "a candidate")
        let weighed = s.composeForms(.mtMoon)
        XCTAssertEqual(weighed.filter { $0.candidate.entryID == fusion.id }.count, 1, "once, in no other form")
        XCTAssertEqual(weighed.first { $0.candidate.entryID == fusion.id }?.candidate.fusion, key)
        XCTAssertTrue(weighed.contains { $0.candidate.entryID == "e6" })
    }
}
