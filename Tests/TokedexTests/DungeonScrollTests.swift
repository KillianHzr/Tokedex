import AppKit
import SwiftUI
import XCTest
@testable import Tokedex

/// The Dungeons tab stays where it is when a region folds or unfolds.
@MainActor
final class DungeonScrollTests: XCTestCase {
    private var window: NSWindow?

    override func tearDown() async throws {
        await MainActor.run { window?.close(); window = nil }
    }

    private func store(_ prepare: (inout CompanionState) -> Void = { _ in }) throws -> CompanionStore {
        var st = CompanionState()
        st.installBaselineSet = true
        st.language = .fr
        st.dungeons.catalog = .new
        prepare(&st)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("dungeon-scroll-\(UUID().uuidString).json")
        try JSONEncoder().encode(st).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return CompanionStore(provider: StubProvider(value: EvoLine(baseID: 16, tree: EvoNode(speciesID: 16, children: []),
                                                                    rarity: .common, names: [:])),
                              clock: { Date(timeIntervalSince1970: 1_800_000_000) }, fileURL: url, rng: SeededRNG(seed: 3), difficulty: 0.1)
    }

    private func pump(_ seconds: Double) { RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds)) }

    private func scrollViews(_ view: NSView) -> [NSScrollView] {
        (view as? NSScrollView).map { [$0] } ?? view.subviews.flatMap(scrollViews)
    }

    private func host(_ nav: PopoverNavigation) throws -> NSScrollView {
        let host = NSHostingView(rootView: DungeonsView(store: try store(), nav: nav).frame(width: PopoverMetrics.contentWidth))
        let window = NSWindow(contentRect: NSRect(x: -10000, y: -10000, width: PopoverMetrics.contentWidth, height: 520),
                              styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = host
        window.orderFrontRegardless()
        self.window = window
        pump(0.5)
        return try XCTUnwrap(scrollViews(host).first)
    }

    private func scroll(_ list: NSScrollView, to y: CGFloat) {
        list.contentView.scroll(to: NSPoint(x: 0, y: y))
        list.reflectScrolledClipView(list.contentView)
        pump(0.3)
    }

    /// Folds or unfolds, then waits for the list to have its new height: a busy CI machine laid it out after the half
    /// second this waited before.
    private func fold(_ region: DungeonRegion, _ nav: PopoverNavigation, in list: NSScrollView) {
        let before = list.documentView!.frame.height
        withAnimation(.easeInOut(duration: 0.15)) { nav.unfoldedRegions.formSymmetricDifference([region]) }
        pump(0.5)
        let deadline = Date(timeIntervalSinceNow: 15)
        var last = list.documentView!.frame.height
        while Date() < deadline {
            pump(0.3)
            let height = list.documentView!.frame.height
            if height == last, height != before { return }
            last = height
        }
    }

    /// The owner, 2026-12-23: scrolled down to open Sinnoh, the list went back up to the day's and week's dungeons.
    func testARegionUnfoldsWithoutMovingTheList() throws {
        for open in [[], [DungeonRegion.kanto]] as [Set<DungeonRegion>] {
            let nav = PopoverNavigation()
            nav.unfoldedRegions = open
            let list = try host(nav)
            func bottom() -> CGFloat { list.documentView!.frame.height - list.contentView.bounds.height }
            scroll(list, to: bottom())
            scroll(list, to: bottom())
            let before = list.contentView.bounds.origin.y, height = list.documentView!.frame.height
            XCTAssertGreaterThan(before, 100, "scrolled down")
            fold(.sinnoh, nav, in: list)
            XCTAssertGreaterThan(list.documentView!.frame.height, height + 500, "Sinnoh's cards are there")
            XCTAssertEqual(list.contentView.bounds.origin.y, before, accuracy: 2, "\(open.count) open")
            fold(.sinnoh, nav, in: list)
            XCTAssertEqual(list.contentView.bounds.origin.y, before, accuracy: 2, "folded back, \(open.count) open")
            window?.close()
        }
    }
}
