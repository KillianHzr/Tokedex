import SwiftUI

/// The Shop's wheel (`PrizeWheel`): the prizes on its wedges as the Bag draws them, the odds beside it, and the spin, asked
/// twice as any purchase. The prize is in the Bag before the wheel turns.
@MainActor
struct PrizeWheelCard: View {
    let store: CompanionStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var angle = 0.0
    @State private var confirming = false
    @State private var isTurning = false
    @State private var won: ItemKind?
    @State private var failed = false

    private static let turnSeconds = 3.6

    var body: some View {
        let l = store.l
        VStack(alignment: .leading, spacing: Design.productCardSpacing) {
            HStack(alignment: .center, spacing: 12) {
                PrizeWheelView(angle: angle).frame(width: 128, height: 136)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 6) {
                    Text(l.wheelTitle).font(.callout.weight(.semibold))
                    Text(l.wheelDescription).font(.caption).foregroundStyle(.secondary)
                        .lineSpacing(Design.productLineSpacing).fixedSize(horizontal: false, vertical: true)
                    odds(.legendaryEgg, PrizeWheel.eggPercent, l)
                    odds(.mint, 100 - PrizeWheel.eggPercent, l)
                }
                Spacer(minLength: 0)
            }
            controls(l)
            ActionFailedNote(failed: $failed, text: l.actionFailed)
        }
        .productCard()
    }

    private func odds(_ kind: ItemKind, _ percent: Int, _ l: L) -> some View {
        HStack(spacing: 5) {
            ItemIconView(kind: kind, size: 18)
            Text(l.itemName(kind)).font(.caption).lineLimit(1).minimumScaleFactor(0.8)
            Spacer(minLength: 4)
            Text(l.oddsPercent(Double(percent))).font(.caption.weight(.bold)).monospacedDigit()
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func controls(_ l: L) -> some View {
        let price = TokenFormatter.compact(PrizeWheel.price)
        if confirming {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(l.wheelConfirm(price)).font(.caption2).foregroundStyle(.secondary)
                    Text(l.remainingAfterPurchase(TokenFormatter.compact(max(0, store.availableTokens - PrizeWheel.price))))
                        .font(.caption2).foregroundStyle(.tertiary).monospacedDigit()
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                Button(l.wheelSpin) { spin() }.buttonStyle(.pill(prominent: true))
                Button(l.cancel) { confirming = false }.buttonStyle(.borderless).controlSize(.small)
            }
            .waitsOutADoubleClick(after: true)
        } else {
            HStack(spacing: 8) {
                if let won, !isTurning {
                    ItemIconView(kind: won, size: 20)
                    Text(l.wheelWon(l.itemName(won))).font(.caption.weight(.semibold))
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text("\(l.shopPriceLabel) \(price)").font(.caption2).foregroundStyle(.tertiary).monospacedDigit()
                }
                Spacer(minLength: 4)
                if isTurning || store.canSpinWheel {
                    Button("\(l.wheelSpin) · \(price)") { confirming = true }
                        .buttonStyle(.pill(prominent: true)).disabled(isTurning)
                } else {
                    ShopMissing(store: store, total: PrizeWheel.price)
                }
            }
        }
    }

    private func spin() {
        confirming = false
        guard !isTurning else { return }
        // Something bought meanwhile: the wallet is short.
        guard let prize = store.spinWheel() else { failed = true; return }
        let wedge = PrizeWheel.wedges.indices.filter { PrizeWheel.wedges[$0] == prize }.randomElement() ?? 0
        let end = PrizeWheel.angle(from: angle, to: wedge, turns: 5, offset: .random(in: -0.36...0.36))
        won = prize
        guard !reduceMotion else { angle = end; return }
        isTurning = true
        withAnimation(.timingCurve(0.12, 0.7, 0.15, 1, duration: Self.turnSeconds)) { angle = end }
        Task {
            try? await Task.sleep(for: .seconds(Self.turnSeconds))
            isTurning = false
        }
    }
}

/// The wheel drawn: flat wedges of two shades with the prizes' own icons, a rim, and the pointer that stays at the top.
@MainActor
struct PrizeWheelView: View {
    let angle: Double

    private static let egg = Color(red: 0.93, green: 0.69, blue: 0.22)
    private static let mint = [Color(red: 0.24, green: 0.47, blue: 0.55), Color(red: 0.19, green: 0.38, blue: 0.47)]
    private static let rim = Color(red: 0.16, green: 0.19, blue: 0.28)

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height - 8)
            ZStack(alignment: .top) {
                wheel(side).rotationEffect(.degrees(angle)).padding(.top, 8)
                Pointer().fill(Color.white).overlay(Pointer().stroke(Self.rim, lineWidth: 1.5))
                    .frame(width: 16, height: 18)
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
        }
    }

    private func wheel(_ side: CGFloat) -> some View {
        let wedges = PrizeWheel.wedges, width = 360 / Double(wedges.count)
        return ZStack {
            ForEach(wedges.indices, id: \.self) { i in
                Wedge(width: width).fill(wedges[i] == .legendaryEgg ? Self.egg : Self.mint[i % 2])
                    .rotationEffect(.degrees(Double(i) * width))
                ItemIconView(kind: wedges[i], size: side * (wedges[i] == .legendaryEgg ? 0.19 : 0.17))
                    .offset(y: -side * 0.33)
                    .rotationEffect(.degrees(Double(i) * width))
            }
            Circle().strokeBorder(Self.rim, lineWidth: 5)
            Circle().fill(Self.rim).frame(width: side * 0.17, height: side * 0.17)
            Circle().fill(Color.white).frame(width: side * 0.07, height: side * 0.07)
        }
        .frame(width: side, height: side)
    }

    /// One wedge centered on the top.
    private struct Wedge: Shape {
        let width: Double
        func path(in rect: CGRect) -> Path {
            let center = CGPoint(x: rect.midX, y: rect.midY)
            var path = Path()
            path.move(to: center)
            path.addArc(center: center, radius: rect.width / 2, startAngle: .degrees(-90 - width / 2),
                        endAngle: .degrees(-90 + width / 2), clockwise: false)
            path.closeSubpath()
            return path
        }
    }

    private struct Pointer: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            path.closeSubpath()
            return path
        }
    }
}
