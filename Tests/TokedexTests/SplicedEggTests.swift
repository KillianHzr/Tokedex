import AppKit
import XCTest
@testable import Tokedex

/// The Super Splicers' egg looks like two type eggs fused (Killian, 2026-12-15), `FusionEggLook.types`.
final class FusionEggLookTests: XCTestCase {
    private let charizard = 6, arcanine = 59, moltres = 146, ponyta = 77, pikachu = 25, bulbasaur = 1
    private let squirtle = 7, starmie = 121, abra = 63

    func testTwoPrimaryTypesApartAreOneEachSide() {
        let look = FusionEggLook.types(head: pikachu, body: bulbasaur)
        XCTAssertEqual(look, FusionEggLook(left: .type(.electric), right: .type(.grass)))
        XCTAssertEqual(FusionEggLook.types(head: squirtle, body: abra),
                       FusionEggLook(left: .type(.water), right: .type(.psychic)))
    }

    func testTheSamePrimaryTakesTheHeadsSecondaryFirst() {
        // Charizard fire/flying + Arcanine fire: the head's flying.
        XCTAssertEqual(FusionEggLook.types(head: charizard, body: arcanine),
                       FusionEggLook(left: .type(.fire), right: .type(.flying)))
    }

    func testTheSamePrimaryFallsBackToTheBodysSecondary() {
        // Arcanine fire + Charizard fire/flying: the head has none, the body's flying.
        XCTAssertEqual(FusionEggLook.types(head: arcanine, body: charizard),
                       FusionEggLook(left: .type(.fire), right: .type(.flying)))
    }

    func testTheSamePrimaryAndSecondaryIsOneOfEach() {
        // Charizard and Moltres are both fire/flying: the primary, then the secondary.
        XCTAssertEqual(FusionEggLook.types(head: charizard, body: moltres),
                       FusionEggLook(left: .type(.fire), right: .type(.flying)))
    }

    func testTheSamePrimaryAloneKeepsTheFusionHalf() {
        XCTAssertEqual(FusionEggLook.types(head: arcanine, body: ponyta),
                       FusionEggLook(left: .type(.fire), right: .fusion))
    }

    func testASpeciesWithoutTypesIsTheStandardFusionEgg() {
        XCTAssertEqual(FusionEggLook.types(head: 99_999, body: 99_998), .standard)
    }

    func testAFusionEggOfATierShowsItOnItsLeft() {
        XCTAssertEqual(FusionEggLook.tier(.uncommon), FusionEggLook(left: .tier(.uncommon), right: .fusion))
        XCTAssertEqual(FusionEggLook.tier(.rare), FusionEggLook(left: .tier(.rare), right: .fusion))
        XCTAssertEqual(FusionEggLook.tier(.legendary), FusionEggLook(left: .tier(.legendary), right: .fusion))
        XCTAssertEqual(FusionEggLook.tier(.common), .standard)
        XCTAssertEqual(FusionEggLook.tier(nil), .standard)
        XCTAssertEqual(FusionEggLook.standard, FusionEggLook(left: .plain, right: .fusion))
    }
}

/// The fusion egg is drawn from its look: each half of its own, hard-edged like the other eggs.
@MainActor
final class FusionEggDrawingTests: XCTestCase {
    private static let looks: [FusionEggLook] = [
        .standard, .tier(.uncommon), .tier(.rare), .tier(.legendary),
        .types(head: 6, body: 59), .types(head: 59, body: 77), .types(head: 25, body: 1), .types(head: 7, body: 63),
    ]

    private func bytes(_ image: NSImage) throws -> [UInt8] {
        let cg = try XCTUnwrap(image.cgImage(forProposedRect: nil, context: nil, hints: nil))
        let rep = NSBitmapImageRep(cgImage: cg)
        let data = try XCTUnwrap(rep.bitmapData)
        return Array(UnsafeBufferPointer(start: data, count: rep.bytesPerRow * rep.pixelsHigh))
    }

    /// The mean color of the opaque pixels of the egg's left (or right) side, away from the seam and the outline.
    private func mean(_ pixels: [UInt8], left: Bool) -> (r: Double, g: Double, b: Double) {
        let n = EggDesigns.pixels
        var sum = (0.0, 0.0, 0.0), count = 0.0
        for y in 0..<n {
            for x in (left ? 14..<28 : 36..<50) where pixels[(y * n + x) * 4 + 3] == 255 {
                sum.0 += Double(pixels[(y * n + x) * 4]); sum.1 += Double(pixels[(y * n + x) * 4 + 1])
                sum.2 += Double(pixels[(y * n + x) * 4 + 2]); count += 1
            }
        }
        return (sum.0 / count, sum.1 / count, sum.2 / count)
    }

    func testEveryLookIsItsOwnHardEdgedEgg() throws {
        let n = EggDesigns.pixels
        var seen: [[UInt8]] = []
        for look in Self.looks {
            let still = EggRenderer.still(.fusion(look))
            XCTAssertTrue(still === EggDesigns.still(.fusion(look)), "\(look) is drawn by its design")
            let pixels = try bytes(still)
            XCTAssertFalse(seen.contains(pixels), "\(look) looks like another fusion egg")
            seen.append(pixels)
            XCTAssertEqual(pixels[((n / 2) * n + n / 2) * 4 + 3], 255, "\(look): the egg in the middle")
            for i in stride(from: 3, to: pixels.count, by: 4) {
                XCTAssertTrue(pixels[i] == 0 || pixels[i] == 255, "\(look): a half-transparent pixel")
            }
            let loop = EggRenderer.idleFrames(.fusion(look))
            XCTAssertEqual(loop.count, EggRenderer.frameCount)
        }
    }

    /// An Uncommon Fusion Egg is green on the left where the plain one is cream, a Rare one blue; the right is violet in
    /// both.
    func testATierFusionEggWearsItsRaritysEggOnItsLeft() throws {
        let plain = mean(try bytes(EggRenderer.still(.fusion(.standard))), left: true)
        let uncommon = mean(try bytes(EggRenderer.still(.fusion(.tier(.uncommon)))), left: true)
        let rare = mean(try bytes(EggRenderer.still(.fusion(.tier(.rare)))), left: true)
        XCTAssertGreaterThan(plain.r, plain.b, "cream is warm")
        XCTAssertGreaterThan(uncommon.g, uncommon.r + 25, "the emerald is green")
        XCTAssertGreaterThan(uncommon.g, uncommon.b + 15)
        XCTAssertGreaterThan(rare.b, rare.r + 40, "the sapphire is blue")
        let right = mean(try bytes(EggRenderer.still(.fusion(.tier(.uncommon)))), left: false)
        let plainRight = mean(try bytes(EggRenderer.still(.fusion(.standard))), left: false)
        XCTAssertGreaterThan(right.b, right.g + 20, "the right half stays violet")
        XCTAssertEqual(right.b, plainRight.b, accuracy: 25)
    }

    /// A spliced egg of fire and water is red on the left and blue on the right.
    func testASplicedEggIsOneTypeEggOnEachSide() throws {
        let pixels = try bytes(EggRenderer.still(.fusion(FusionEggLook(left: .type(.fire), right: .type(.water)))))
        let fire = mean(pixels, left: true), water = mean(pixels, left: false)
        XCTAssertGreaterThan(fire.r, fire.b)
        XCTAssertGreaterThan(water.b, water.r)
    }
}
