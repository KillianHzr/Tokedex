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
