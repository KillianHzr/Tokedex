import XCTest
@testable import Tokedex

@MainActor
final class PlaceScenesRedrawnTests: XCTestCase {
    private func fingerprint(_ id: String) -> UInt64 {
        let scene = PlaceScenes.scene(id)
        var canvas = EggCanvas(size: 64)
        scene.draw(scene.still, &canvas)
        return canvas.pixels.reduce(14_695_981_039_346_656_037) { ($0 ^ UInt64($1)) &* 1_099_511_628_211 }
    }

    private let replaced: [String: UInt64] = [
        "birthIsland": 9_447_136_127_890_422_789,
        "southernIsland": 1_525_838_825_106_084_650,
        "splitDecisionRuins": 17_681_183_682_906_561_483,
    ]

    func testTheThreeRedrawnScenesDifferFromTheirFirstDrawing() {
        for (id, old) in replaced { XCTAssertNotEqual(fingerprint(id), old, "\(id) \(fingerprint(id))") }
    }
}
