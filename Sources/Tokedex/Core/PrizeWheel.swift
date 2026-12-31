import Foundation

/// The Shop's wheel (issue #284, Killian 2026-12-31: "tant qu'on paie c'est ok"): a billion tokens a spin, as often as
/// the wallet allows, a Legendary Egg one time in four, else a Mint.
enum PrizeWheel {
    static let price = 1_000_000_000
    static let eggPercent = 25
    /// The wedges as drawn, clockwise from the top: as many of each prize as its odds say.
    static let wedges: [ItemKind] = [.legendaryEgg, .mint, .mint, .mint, .legendaryEgg, .mint, .mint, .mint]

    static func prize(roll: UInt64) -> ItemKind { roll % 100 < UInt64(eggPercent) ? .legendaryEgg : .mint }

    /// The turn, in degrees and always forward from `angle`, that stops the pointer at the top on `wedge`. `offset`, from
    /// -0.5 to 0.5, is where in the wedge.
    static func angle(from angle: Double, to wedge: Int, turns: Int, offset: Double) -> Double {
        let width = 360 / Double(wedges.count)
        let target = -(Double(wedge) + offset) * width
        let ahead = (target - angle).truncatingRemainder(dividingBy: 360)
        return angle + Double(turns) * 360 + (ahead < 0 ? ahead + 360 : ahead)
    }

    /// The wedge under the pointer once the wheel turned by `angle`.
    static func wedge(at angle: Double) -> Int {
        let width = 360 / Double(wedges.count)
        let under = (-angle / width).rounded()
        return Int(under - (under / Double(wedges.count)).rounded(.down) * Double(wedges.count))
    }
}

extension CompanionStore {
    var canSpinWheel: Bool { availableTokens >= PrizeWheel.price }

    /// Pays a spin and puts its prize in the Bag at once: the turn the Shop shows only tells it, so closing the app under
    /// way loses nothing. Nil when the wallet is short.
    func spinWheel() -> ItemKind? {
        guard canSpinWheel else { return nil }
        spendTokens(PrizeWheel.price)
        let prize = PrizeWheel.prize(roll: drawSeed())
        changeBag(prize, by: 1)
        noteLuck([LuckDraw(at: currentDate, kind: .prizeWheel, odds: Double(PrizeWheel.eggPercent) / 100,
                           hits: prize == .legendaryEgg ? 1 : 0)])
        AppLog.write("shop: the wheel gave \(prize.rawValue)")
        persist()
        return prize
    }
}

extension L {
    var wheelTitle: String { t("행운의 돌림판", "The Wheel", "ルーレット", "La Ruleta", "La Roue", "A Roleta", "Das Glücksrad", "Колесо удачи") }
    var wheelDescription: String {
        t("토큰을 내고 돌려요. 원하는 만큼 돌릴 수 있어요. 나온 것은 가방에 들어가요.",
          "Pay and spin, as often as you like. What it stops on goes in your Bag.",
          "トークンを払って回します。何度でも回せます。止まったものはバッグに入ります。",
          "Paga y gira, tantas veces como quieras. Lo que salga va a tu Bolsa.",
          "Paie et fais tourner, autant de fois que tu veux. Ce qui sort va dans ton Sac.",
          "Pague e gire, quantas vezes quiser. O que sair vai para a sua Bolsa.",
          "Bezahle und drehe, so oft du willst. Was herauskommt, landet im Beutel.",
          "Платите и крутите сколько угодно. Выигрыш попадёт в сумку.")
    }
    var wheelSpin: String { t("돌리기", "Spin", "回す", "Girar", "Tourner", "Girar", "Drehen", "Крутить") }
    func wheelConfirm(_ price: String) -> String {
        t("\(price) 토큰을 내고 돌릴까요?", "Spin for \(price)?", "\(price)で回しますか？", "¿Girar por \(price)?", "Tourner pour \(price) ?",
          "Girar por \(price)?", "Für \(price) drehen?", "Крутить за \(price)?")
    }
    func wheelWon(_ name: String) -> String {
        t("당첨: \(name)", "You got: \(name)", "当たり：\(name)", "Te ha tocado: \(name)", "Tu gagnes : \(name)", "Você ganhou: \(name)",
          "Gewonnen: \(name)", "Вам выпало: \(name)")
    }
}
