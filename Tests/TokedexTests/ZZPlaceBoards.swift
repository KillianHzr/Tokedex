import AppKit
import XCTest
@testable import Tokedex

/// Not committed images: the boards of a batch of places, each scene at four times its size with its French name and,
/// beside it, what the menu bar shows of it. Runs only with `PTB_BOARD_DIR` set to the output folder.
@MainActor
final class ZZPlaceBoards: XCTestCase {
    func testKantoJohtoBoards() throws {
        guard let out = ProcessInfo.processInfo.environment["PTB_BOARD_DIR"] else { throw XCTSkip("no dir") }
        try board(.kanto, to: out + "/17-kanto-johto-kanto.png")
        try board(.johto, to: out + "/17-kanto-johto-johto.png")
    }

    func testHoennSinnohBoards() throws {
        guard let out = ProcessInfo.processInfo.environment["PTB_BOARD_DIR"] else { throw XCTSkip("no dir") }
        try board(.hoenn, to: out + "/18-hoenn-sinnoh-hoenn.png")
        try board(.sinnoh, to: out + "/18-hoenn-sinnoh-sinnoh.png")
    }

    func testUnovaKalosAlolaBoards() throws {
        guard let out = ProcessInfo.processInfo.environment["PTB_BOARD_DIR"] else { throw XCTSkip("no dir") }
        try board(.unova, to: out + "/19-unova-kalos-alola-unova.png")
        try board(.kalos, to: out + "/19-unova-kalos-alola-kalos.png")
        try board(.alola, to: out + "/19-unova-kalos-alola-alola.png")
    }

    func testGalarHisuiPaldeaBoards() throws {
        guard let out = ProcessInfo.processInfo.environment["PTB_BOARD_DIR"] else { throw XCTSkip("no dir") }
        try board(.galar, to: out + "/20-galar-hisui-paldea-galar.png")
        try board(.hisui, to: out + "/20-galar-hisui-paldea-hisui.png")
        try board(.paldea, to: out + "/20-galar-hisui-paldea-paldea.png")
    }

    func testFusionLabBoards() throws {
        guard let out = ProcessInfo.processInfo.environment["PTB_BOARD_DIR"] else { throw XCTSkip("no dir") }
        try board(FusionLab.all.map { (DungeonID(fusionLab: $0.id), $0.name(L(.fr))) }, to: out + "/31-fusion-labs.png")
    }

    private func board(_ region: DungeonRegion, to path: String) throws {
        try board(DungeonPlace.all.filter { $0.region == region }.map { (DungeonID(place: $0.id), $0.name(L(.fr))) }, to: path)
    }

    private func board(_ places: [(id: DungeonID, name: String)], to path: String) throws {
        let columns = 3, scale = 4, cell = 64 * scale, barScale = 3
        let cellWidth = cell + 24 + 36 * barScale + 24, cellHeight = cell + 44
        let rows = (places.count + columns - 1) / columns
        let width = cellWidth * columns, height = cellHeight * rows
        let ctx = try XCTUnwrap(CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        ctx.setFillColor(CGColor(red: 0.16, green: 0.17, blue: 0.2, alpha: 1))
        ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))
        ctx.interpolationQuality = .none
        let graphics = NSGraphicsContext(cgContext: ctx, flipped: false)
        for (i, entry) in places.enumerated() {
            let x = CGFloat((i % columns) * cellWidth + 12), top = CGFloat(height - (i / columns) * cellHeight)
            let id = entry.id
            if let image = DungeonSprites.image(id) {
                ctx.draw(image, in: CGRect(x: x, y: top - 32 - CGFloat(cell), width: CGFloat(cell), height: CGFloat(cell)))
            }
            if let trimmed = DungeonSprites.trimmedImage(id) {
                let layout = AppDelegate.menuBarLayout(for: CGSize(width: trimmed.width, height: trimmed.height), up: false)
                let bx = x + CGFloat(cell) + 12, by = top - 32 - CGFloat(cell)
                ctx.setFillColor(CGColor(red: 0.1, green: 0.1, blue: 0.12, alpha: 1))
                ctx.fill(CGRect(x: bx, y: by, width: layout.canvas.width * CGFloat(barScale), height: layout.canvas.height * CGFloat(barScale)))
                ctx.draw(trimmed, in: CGRect(x: bx + layout.rect.minX * CGFloat(barScale), y: by + layout.rect.minY * CGFloat(barScale),
                                             width: layout.rect.width * CGFloat(barScale), height: layout.rect.height * CGFloat(barScale)))
                let real = CGRect(x: bx, y: by + 80, width: layout.rect.width, height: layout.rect.height)
                ctx.draw(trimmed, in: real)
            }
            NSGraphicsContext.current = graphics
            NSAttributedString(string: entry.name, attributes: [.font: NSFont.systemFont(ofSize: 18, weight: .semibold),
                                                                        .foregroundColor: NSColor.white])
                .draw(at: NSPoint(x: x, y: top - 26))
        }
        let rep = NSBitmapImageRep(cgImage: try XCTUnwrap(ctx.makeImage()))
        try FileManager.default.createDirectory(atPath: (path as NSString).deletingLastPathComponent, withIntermediateDirectories: true)
        try XCTUnwrap(rep.representation(using: .png, properties: [:])).write(to: URL(fileURLWithPath: path))
    }
}
