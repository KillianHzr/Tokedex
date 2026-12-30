import Foundation

/// What the Pokémon graduated since candies are given at each hatch brought new (Killian, 2026-12-29: "que les
/// nouveautés"). It goes on while a chain is on, and stays once over until the player has read it. Only its dates are
/// kept: the Pokédex tells the rest (`CompanionStore.candyRecapNews`).
struct CandyRecap: Codable, Equatable, Sendable {
    var since: Date
    /// Nil while a chain is on.
    var until: Date?
    /// Pikachu's costumes won meanwhile, which no record of the Pokédex dates.
    var pikachuCostumes: [PikachuCostume] = []
    /// The times without candies, when it went on before being read: what came then is not theirs.
    var gaps: [Gap] = []

    struct Gap: Codable, Equatable, Sendable { let from, to: Date }

    func covers(_ date: Date) -> Bool {
        date >= since && until.map { date <= $0 } != false && !gaps.contains { $0.from < date && date < $0.to }
    }

    /// Candies are chained again before it was read.
    mutating func resume(at now: Date) {
        if let until { gaps.append(Gap(from: until, to: now)) }
        until = nil
    }
}

/// One cell of the recap: a look the collection did not have.
struct NewCatch: Equatable, Sendable, Identifiable {
    /// In the recap's order, the rarest news first.
    enum Kind: Int, CaseIterable, Sendable { case shiny, gigantamax, costume, form, fusion, species }

    let kind: Kind
    let speciesID: Int
    var form: PokemonForm?
    var isShiny = false
    var fusion: FusionKey?
    var names: [String: String]?

    var id: String { "\(kind.rawValue):\(speciesID):\(form?.rawValue ?? ""):\(isShiny):\(fusion.map { "\($0.head).\($0.body)" } ?? "")" }
}

/// An egg or a stone of the Bag put aside to incubate after the egg under way (Killian, 2026-12-29: with candies given
/// at each hatch no Pokémon is ever there to send off, so the Bag's eggs could never be used).
enum NextEgg: Codable, Equatable, Sendable {
    case item(ItemKind)
    case costume(month: Int)
    case dungeon(id: String)
    case wearer(id: String)
    case spliced(id: String)

    init(_ chain: EggChain) {
        switch chain {
        case .item(let kind): self = .item(kind)
        case .costume(let month): self = .costume(month: month)
        }
    }

    var hatchesFusion: Bool {
        switch self {
        case .item(let kind): kind.isFusionEgg
        case .spliced: true
        case .costume, .dungeon, .wearer: false
        }
    }
}

extension CompanionState {
    /// Whether the Bag still holds this egg.
    func holds(_ egg: NextEgg) -> Bool {
        switch egg {
        case .item(let kind): (kind.chainsAsEgg || kind.stoneType != nil) && (inventory[kind.rawValue] ?? 0) > 0
        case .costume(let month): costumeEggs.contains { $0.month == month }
        case .dungeon(let id): dungeons.eggs.contains { $0.id == id }
        case .wearer(let id): wearerEggs.contains { $0.id == id }
        case .spliced(let id): splicedEggs.contains { $0.id == id }
        }
    }
}

extension CompanionStore {
    /// The recap's cells, by kind then the latest first, a line in the order it evolves: each look in one place, under
    /// the rarest thing it is. What the Pokédex held before counts, graduated only, as everywhere else.
    func makeCandyRecapNews() -> [NewCatch] {
        guard let recap = state.candyRecap else { return [] }
        var species = Set<Int>(), forms = Set<DexSpeciesKey>(), shinies = Set<DexSpeciesKey>(), costumes = Set<String>()
        func stages(_ e: DexEntry) -> [CostumeEntry] {
            e.costume.map { CostumeCatalog.stages(code: $0, chain: e.chainOrder, form: e.form) } ?? []
        }
        func hold(_ e: DexEntry) {
            let keys = e.chainOrder.map { DexSpeciesKey(speciesID: $0, form: e.form) }
            species.formUnion(e.chainOrder)
            forms.formUnion(keys)
            if e.isShiny { shinies.formUnion(keys) }
            costumes.formUnion(stages(e).map(\.key))
        }
        let graduated = state.dex.filter { !$0.isReleased }
        guard graduated.contains(where: { $0.caughtAt.map(recap.covers) == true }) || !recap.pikachuCostumes.isEmpty || state.fusionDex.contains(where: { recap.covers($0.firstAt) })
        else { return [] }
        var earlier = graduated.filter { $0.caughtAt.map { $0 < recap.since } ?? true }
        earlier.forEach(hold)
        var news: [[NewCatch]] = []   // one catch each
        for e in graduated {
            guard let caughtAt = e.caughtAt, caughtAt >= recap.since else { continue }
            defer { hold(e); earlier.append(e) }
            guard recap.covers(caughtAt) else { continue }
            let newCostumes = Dictionary(stages(e).filter { !costumes.contains($0.key) }.map { ($0.speciesID, $0) }, uniquingKeysWith: { a, _ in a })
            let bringsWearer = GigantamaxFactor.bringsFirstWearer(finalID: e.finalID, hasFactor: e.hasGigantamaxFactor, among: earlier)
            news.append(e.chainOrder.compactMap { id in
                let key = DexSpeciesKey(speciesID: id, form: e.form)
                let kind: NewCatch.Kind? = newCostumes[id] != nil ? .costume
                    : e.isShiny && !shinies.contains(key) ? .shiny
                    : !species.contains(id) ? .species
                    : !forms.contains(key) ? .form
                    : bringsWearer && id == e.finalID ? .gigantamax : nil   // a species had, but never with the factor
                return kind.map {
                    NewCatch(kind: $0, speciesID: id, form: e.spriteForm(at: id), isShiny: e.isShiny, names: e.names?[id])
                }
            })
        }
        news += recap.pikachuCostumes.map { [NewCatch(kind: .costume, speciesID: PikachuCostume.speciesID, form: $0.form)] }
        news += state.fusionDex.filter { recap.covers($0.firstAt) }.map {
            [NewCatch(kind: .fusion, speciesID: $0.key.body, isShiny: $0.isShiny, fusion: $0.key)]
        }
        let latest = news.reversed().flatMap { $0 }
        return NewCatch.Kind.allCases.flatMap { kind in latest.filter { $0.kind == kind } }
    }

    /// The recap waits to be read: its candies are over, and they brought something new.
    var candyRecapWaits: Bool { state.candyRecap?.until != nil && !candyRecapNews.isEmpty }

    /// The first egg put aside that can hatch now, else the chain's: what the next graduation incubates. Nil: the free egg.
    var upcomingEgg: NextEgg? {
        state.nextEggs.first(where: canHatchNext) ?? state.eggChain.flatMap { hasChainEgg($0) ? NextEgg($0) : nil }
    }

    /// Whether this egg of the Bag can hatch at the next graduation, and is not the one it gives for free.
    func canHatchNext(_ egg: NextEgg) -> Bool {
        guard state.holds(egg) else { return false }
        switch egg {
        case .item(let kind) where kind.chainsAsEgg: return hasChainEgg(.item(kind))
        case .costume(let month): return hasChainEgg(.costume(month: month))
        case .spliced: return fusionsOpen
        case .item, .dungeon, .wearer: return true
        }
    }

    /// Whether the Bag offers to put this egg aside: while candies graduate each Pokémon as it hatches, when its own
    /// button never comes.
    func offersNextEgg(_ egg: NextEgg) -> Bool { !chainedCandies.isEmpty && canHatchNext(egg) }

    /// This egg's place among those put aside, from 1. Nil when it is not, or cannot hatch now: the others go first.
    func nextEggPlace(_ egg: NextEgg) -> Int? { state.nextEggs.filter(canHatchNext).firstIndex(of: egg).map { $0 + 1 } }
}
