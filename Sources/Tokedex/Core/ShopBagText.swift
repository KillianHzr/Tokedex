import Foundation

/// The Shop's and the Bag's tabs (#183): the eggs, the raising and the dungeons under Prof. Oak's card; the raising,
/// the dungeons, the badges and the artifacts in the Bag.
extension L {
    /// The raising tab: the Pokémon raised, the graduated ones and what is kept for good (the Bag's eggs too). Short
    /// enough for one of the Bag's four segments with its count ("Выращивание" was not, `ShopBagTabsTests`).
    var raisingTab: String {
        t("육성", "Raising", "育成", "Crianza", "Élevage", "Criação", "Aufzucht", "Рост")
    }

    /// The section of what a graduated Pokémon uses (the Mint), in the raising tab.
    var shopGraduatedSection: String {
        t("졸업한 포켓몬에게", "For graduated Pokémon", "卒業したポケモンに", "Para los Pokémon graduados",
          "Pour les Pokémon diplômés", "Para os Pokémon formados", "Für verabschiedete Pokémon", "Для выпускников")
    }

    /// The fusions' tab, in the Shop and the Bag: the fusion eggs, Splicers, Reverser and Candy.
    var fusionsTab: String { hatchModeFusion }

    /// A Shop tab's title.
    func shopTab(_ tab: CompanionStore.ShopTab) -> String {
        switch tab {
        case .eggs: shopSection(.eggs)
        case .raising: raisingTab
        case .dungeons: dungeonsTab
        case .fusions: fusionsTab
        }
    }
}

/// The Bag's eggs used one after another (`EggChainControls`).
extension L {
    var eggChainStart: String {
        t("이어서 쓰기", "Use them all", "続けて使う", "Usar todos", "Enchaîner", "Usar todos", "Alle nutzen", "Использовать все")
    }
    var eggChainStop: String { t("멈추기", "Stop", "やめる", "Parar", "Arrêter", "Parar", "Stoppen", "Остановить") }
    var eggChainHint: String {
        t("졸업할 때마다 하나씩, 다 쓸 때까지", "One after each graduation, until none is left",
          "卒業するたびに1個ずつ、なくなるまで", "Uno tras cada graduación, hasta que no quede ninguno",
          "Un après chaque diplôme, jusqu'au dernier", "Um após cada formatura, até acabarem",
          "Eins nach jedem Abschied, bis keins mehr da ist", "По одному после каждого выпуска, пока не закончатся")
    }
    /// On, but with nothing to use at the next graduation (`CompanionStore.hasChainEgg`).
    var eggChainPaused: String {
        t("잠시 멈춤: 지금은 이 알을 쓰지 않아요", "On hold: these eggs are not used for now",
          "一時停止中：今はこのタマゴを使いません", "En pausa: por ahora estos huevos no se usan",
          "En pause : ces œufs ne servent pas pour l'instant", "Em pausa: por enquanto estes ovos não são usados",
          "Pausiert: Diese Eier werden gerade nicht genutzt", "На паузе: эти яйца пока не используются")
    }
    var eggChainOn: String {
        t("이어서 쓰는 중: 다음 졸업 때 하나", "In a row: the next one at your next graduation",
          "続けて使用中：次の卒業で1個", "En serie: el siguiente, en tu próxima graduación",
          "Enchaînés : le suivant au prochain diplôme", "Em sequência: o próximo na próxima formatura",
          "In Folge: das nächste beim nächsten Abschied", "Подряд: следующее при следующем выпуске")
    }
}

/// The candies given at each hatch (`CandyChainControls`, `CandyChainBanner`).
extension L {
    /// Beside "Use", which gives them to the Pokémon raised now: it says when instead of "Use them all".
    var candyChainStart: String {
        t("부화마다 쓰기", "Use at each hatch", "孵化ごとに使う", "Usar en cada eclosión", "Enchaîner", "Usar a cada eclosão", "Bei jedem Schlüpfen nutzen", "Давать при вылуплении")
    }
    var candyChainHint: String {
        t("앞으로 부화하는 포켓몬마다 졸업할 만큼, 다 쓸 때까지", "Each Pokémon that hatches gets enough to graduate, until none is left",
          "これから生まれるポケモンに卒業できるだけ、なくなるまで", "A cada Pokémon que salga del huevo, los justos para graduarse, hasta que no quede ninguno",
          "À chaque éclosion, de quoi passer le diplôme, jusqu'au dernier", "A cada Pokémon que sair do ovo, o bastante para se formar, até acabarem",
          "Jedes geschlüpfte Pokémon bekommt genug für seinen Abschied, bis keine Bonbons mehr da sind", "Каждому вылупившемуся покемону, сколько нужно для выпуска, пока не закончатся")
    }
    var candyChainOn: String {
        t("켜짐: 다음 부화 때 사용", "On: used at the next hatch", "オン：次の孵化で使います", "Activado: se usan en la próxima eclosión",
          "Enchaînés : à la prochaine éclosion", "Ativado: usados na próxima eclosão", "An: beim nächsten Schlüpfen", "Включено: при следующем вылуплении")
    }
    /// On, but the next egg hatches what these candies do nothing for (`CompanionStore.nextHatchTakes`).
    func candyChainPaused(_ kind: ItemKind) -> String {
        kind == .fusionCandy
            ? t("잠시 멈춤: 다음 알은 포켓몬이에요", "On hold: the next egg is a Pokémon", "一時停止中：次のタマゴはポケモンです",
                "En pausa: el próximo huevo es un Pokémon", "En pause : le prochain œuf est un Pokémon",
                "Em pausa: o próximo ovo é um Pokémon", "Pausiert: Das nächste Ei ist ein Pokémon", "На паузе: в следующем яйце покемон")
            : t("잠시 멈춤: 다음 알은 퓨전이에요", "On hold: the next egg is a fusion", "一時停止中：次のタマゴはフュージョンです",
                "En pausa: el próximo huevo es una fusión", "En pause : le prochain œuf est une fusion",
                "Em pausa: o próximo ovo é uma fusão", "Pausiert: Das nächste Ei ist eine Fusion", "На паузе: в следующем яйце слияние")
    }
    var candyChainBannerTitle: String {
        t("사탕 자동 사용 중", "Candies on automatic", "アメを自動で使用中", "Caramelos en automático",
          "Bonbons enchaînés", "Doces no automático", "Bonbons automatisch", "Конфеты автоматически")
    }
    var candyChainBannerBody: String {
        t("부화할 때마다, 다 쓸 때까지", "At each hatch, until none is left", "孵化するたびに、なくなるまで", "En cada eclosión, hasta que no quede ninguno",
          "À chaque éclosion, jusqu'au dernier", "A cada eclosão, até acabarem", "Bei jedem Schlüpfen, bis alle weg sind", "При каждом вылуплении, пока не закончатся")
    }
}

/// The eggs put aside (`NextEggControls`) and what the candies brought new (`CandyRecapScreen`).
extension L {
    var nextEggStart: String {
        t("다음에 품기", "Hatch next", "次に温める", "Incubar a continuación", "Incuber ensuite", "Chocar em seguida", "Danach ausbrüten", "Следующим")
    }
    func nextEggHint(raising: Bool) -> String {
        raising
            ? t("지금 키우는 포켓몬 다음에", "Right after the Pokémon you are raising", "育てているポケモンのあとに", "Justo después del Pokémon que crías",
                "Juste après le Pokémon en cours", "Logo após o Pokémon que você cria", "Gleich nach dem aktuellen Pokémon", "Сразу после текущего покемона")
            : t("지금 품은 알 다음에", "Right after your current egg", "今のタマゴのあとに", "Justo después del huevo actual",
                "Juste après l'œuf en cours", "Logo após o ovo atual", "Gleich nach dem aktuellen Ei", "Сразу после текущего яйца")
    }
    /// Others are put aside already: it goes after them.
    var nextEggHintInLine: String {
        t("줄 세운 알 다음에", "After the eggs in line", "順番待ちのタマゴのあとに", "Después de los huevos en cola",
          "Après les œufs en file", "Depois dos ovos na fila", "Nach den eingereihten Eiern", "После яиц в очереди")
    }
    /// Put aside, at this place in the list.
    func nextEggQueued(_ place: Int) -> String {
        place == 1
            ? t("다음 알이에요", "Your next egg", "次のタマゴです", "Tu próximo huevo", "Ton prochain œuf", "Seu próximo ovo", "Dein nächstes Ei", "Ваше следующее яйцо")
            : t("대기 순서: \(place)번째", "In line: no. \(place)", "順番待ち：\(place)番目", "En cola: n.º \(place)", "En file : n° \(place)",
                "Na fila: nº \(place)", "In der Reihe: Nr. \(place)", "В очереди: № \(place)")
    }

    func candyRecapCount(_ n: Int) -> String {
        let ru = n % 10 == 1 && n % 100 != 11 ? "новинка" : (2...4).contains(n % 10) && !(12...14).contains(n % 100) ? "новинки" : "новинок"
        return t("새로운 것 \(n)개", "\(n) new", "新しいもの\(n)件", "\(n) \(n == 1 ? "novedad" : "novedades")", "\(n) \(n == 1 ? "nouveauté" : "nouveautés")",
                 "\(n) \(n == 1 ? "novidade" : "novidades")", "\(n) neu", "\(n) \(ru)")
    }
    var candyRecapTitle: String {
        t("도감에 새로 추가", "New in your Pokédex", "図鑑の新しいもの", "Nuevo en tu Pokédex", "Nouveau dans ton Pokédex",
          "Novo na sua Pokédex", "Neu in deinem Pokédex", "Новое в покедексе")
    }
    var candyRecapOver: String {
        t("사탕 자동 사용 끝", "Automatic candies: done", "アメの自動使用が終了", "Caramelos automáticos: fin", "Bonbons enchaînés : fini",
          "Doces automáticos: fim", "Automatische Bonbons: fertig", "Автоконфеты: завершено")
    }
    func newCatchKind(_ kind: NewCatch.Kind) -> String {
        switch kind {
        case .shiny: dexStatsShinies
        case .gigantamax: t("거다이맥스", "Gigantamax", "キョダイマックス", "Gigamax", "Gigamax", "Gigantamax", "Gigadynamax", "Гигантамакс")
        case .costume: costumesTitle
        case .form: t("새 폼", "New forms", "新しいフォルム", "Formas nuevas", "Nouvelles formes", "Novas formas", "Neue Formen", "Новые формы")
        case .fusion: hatchModeFusion
        case .species: t("새 포켓몬", "New Pokémon", "新しいポケモン", "Pokémon nuevos", "Nouveaux Pokémon", "Novos Pokémon", "Neue Pokémon", "Новые покемоны")
        }
    }
}
