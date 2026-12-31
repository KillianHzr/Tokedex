import XCTest
@testable import Tokedex

@MainActor
final class PlaceScenesGalarHisuiPaldeaTests: XCTestCase {
    private var places: [DungeonPlace] { DungeonPlace.all.filter { $0.region == .galar || $0.region == .hisui || $0.region == .paldea } }

    private func pixels(_ scene: DungeonScene) -> [UInt8] {
        var canvas = EggCanvas(size: 64)
        scene.draw(scene.still, &canvas)
        return canvas.pixels
    }

    private func opaque(_ pixels: [UInt8]) -> Int { stride(from: 3, to: pixels.count, by: 4).filter { pixels[$0] > 0 }.count }

    func testTheBatchHasTwentySixPlaces() {
        XCTAssertEqual(places.count, 26)
    }

    func testEveryPlaceOfGalarHisuiPaldeaHasASceneOfItsOwn() {
        let provisional = pixels(PlaceScenes.provisional)
        for place in places { XCTAssertFalse(pixels(place.scene) == provisional, place.id) }
    }

    func testNoTwoPlacesOfTheBatchShareAScene() {
        XCTAssertTrue(Set(places.map { pixels($0.scene) }).count == places.count)
    }

    func testASceneLeavesTheCanvasNeitherEmptyNorBare() {
        for place in places { XCTAssertGreaterThan(opaque(pixels(place.scene)), 400, place.id) }
    }

    func testTheMenuBarCropOfEveryPlaceKeepsEnoughToRead() throws {
        for place in places {
            let image = try XCTUnwrap(DungeonSprites.trimmedImage(DungeonID(place: place.id)), place.id)
            XCTAssertGreaterThanOrEqual(image.height, 24, place.id)
            XCTAssertGreaterThanOrEqual(image.width, 24, place.id)
            let layout = AppDelegate.menuBarLayout(for: CGSize(width: image.width, height: image.height), up: false)
            XCTAssertGreaterThanOrEqual(layout.rect.height, 12, place.id)
        }
    }

    func testTheKeysOfTheBatchAreExactlyItsPlaces() {
        XCTAssertEqual(Set(PlaceScenes.galarHisuiPaldea.keys), Set(places.map(\.id)))
    }

    func testNoPlaceOfTheCatalogStaysOnTheProvisionalScene() {
        let provisional = pixels(PlaceScenes.provisional)
        for place in DungeonPlace.all {
            XCTAssertNotNil(PlaceScenes.own[place.id], place.id)
            XCTAssertFalse(pixels(place.scene) == provisional, place.id)
        }
    }
}
