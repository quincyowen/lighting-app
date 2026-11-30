import XCTest
@testable import LightEngine

final class FixtureSwapTests: XCTestCase {
    func testCanonical() {
        XCTAssertEqual(FixtureSwap.canonical(" Intensity "), "dimmer")
        XCTAssertEqual(FixtureSwap.canonical("R"), "red")
        XCTAssertEqual(FixtureSwap.canonical("Zoom"), "zoom")
    }

    func testMap() {
        let values: [String: Double] = ["Intensity": 0.8, "R": 1, "Green": 0.5, "Zoom": 0.3, "Dim": 0.2]
        let r = FixtureSwap.map(values: values, to: ["Dimmer", "Red", "Green", "Blue"])
        XCTAssertEqual(r.mapped, ["Dimmer": 0.2, "Red": 1, "Green": 0.5])
        XCTAssertEqual(r.dropped, ["Intensity", "Zoom"])
        XCTAssertEqual(FixtureSwap.map(values: ["W": 0.4], to: ["White", "white"]), SwapResult(mapped: ["White": 0.4, "white": 0.4], dropped: []))
    }
}
