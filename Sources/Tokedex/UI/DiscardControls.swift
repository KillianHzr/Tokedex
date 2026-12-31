import AppKit
import SwiftUI

/// The bin at the end of a Bag card's title: opens the card's `DiscardStrip` (issue #286).
@MainActor
struct DiscardButton: View {
    let store: CompanionStore
    let item: NextEgg
    let name: String
    @Binding var isOpen: Bool

    var body: some View {
        if store.discardableCount(item) > 0 {
            Button { isOpen.toggle() } label: {
                Image(systemName: "trash").font(.system(size: 11, weight: .medium))
                    .frame(width: 20, height: 20).contentShape(Rectangle())
            }
            .buttonStyle(.plain).foregroundStyle(.secondary)
            .hoverTip(store.l.discardStart)
            .accessibilityLabel("\(store.l.discardStart) \(name)")
        }
    }
}

/// Throws an item of the Bag away: how many, then a second question before it is gone ("double confirmation pour éviter
/// les misclic", issue #286). In the card, as the Bag's other questions: a sheet outlives the popover.
@MainActor
struct DiscardStrip: View {
    let store: CompanionStore
    let item: NextEgg
    let name: String
    @Binding var isOpen: Bool
    @State private var count = 1
    @State private var asksAgain = false

    var body: some View {
        let l = store.l
        let held = store.discardableCount(item)
        if isOpen, held > 0 {
            let chosen = min(count, held)
            VStack(alignment: .leading, spacing: 6) {
                Label(asksAgain ? l.discardSure(name, chosen) : l.discardHowMany(name), systemImage: asksAgain ? "exclamationmark.triangle" : "trash")
                    .font(.caption.weight(.semibold)).fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 8) {
                    if !asksAgain, held > 1 {
                        Stepper(value: Binding { chosen } set: { count = $0 }, in: 1...held) {
                            Text("×\(chosen)").font(.callout.weight(.semibold)).monospacedDigit()
                        }
                        .fixedSize()
                        .accessibilityLabel(name).accessibilityValue("\(chosen)")
                        if chosen < held {
                            Button(l.discardAll(held)) { count = held }.buttonStyle(.borderless).controlSize(.small)
                        }
                    }
                    Spacer(minLength: 4)
                    if asksAgain {
                        Button(l.discardForGood) { store.discard(item, count: chosen); close() }.buttonStyle(.pill())
                        Button(l.cancel) { close() }.buttonStyle(.pill(prominent: true))
                    } else {
                        Button(l.cancel) { close() }.buttonStyle(.borderless).controlSize(.small)
                        Button(l.discardStart) { asksAgain = true }.buttonStyle(.pill())
                    }
                }
            }
            .waitsOutADoubleClick(after: asksAgain)
            .padding(8)
            .background(RoundedRectangle(cornerRadius: 8).fill(Color.primary.opacity(0.06)))
            .onChange(of: held) { _, _ in asksAgain = false }
            .onDisappear { asksAgain = false; count = 1 }
        }
    }

    private func close() {
        isOpen = false
        asksAgain = false
        count = 1
    }
}

/// Lets no click through until a double click's second one has passed: the question it opened stood under the pointer, and
/// was answered with it. `step`: what changes when the next question comes.
@MainActor
private struct DoubleClickGuard<Step: Equatable>: ViewModifier {
    let step: Step
    @State private var openStep: Step?

    func body(content: Content) -> some View {
        content.allowsHitTesting(openStep == step)
            .task(id: step) {
                openStep = nil
                try? await Task.sleep(for: .seconds(NSEvent.doubleClickInterval))
                if !Task.isCancelled { openStep = step }
            }
    }
}

extension View {
    func waitsOutADoubleClick(after step: some Equatable) -> some View { modifier(DoubleClickGuard(step: step)) }
}
