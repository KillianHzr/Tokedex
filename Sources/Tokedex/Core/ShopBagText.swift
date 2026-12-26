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
