import XCTest
@testable import LightEngine

final class ColorDistanceTests: XCTestCase {
func testDistance() {
        XCTAssertEqual(ColorDistance.distance((0, 0, 0), (1, 1, 1)), 3.0.squareRoot(), accuracy: 1e-9)
        XCTAssertEqual(ColorDistance.distance((0.2, 0.4, 0.6), (0.2, 0.4, 0.6)), 0)
        XCTAssertEqual(ColorDistance.distance((1, 0, 0), (0, 0, 0)), 1, accuracy: 1e-9)
    }

    func testNearest() {
        let palette: [(r: Double, g: Double, b: Double)] = [(1, 0, 0), (0, 1, 0), (0, 0, 1)]
        XCTAssertEqual(ColorDistance.nearestIndex(of: (0.1, 0.8, 0.2), in: palette), 1)
        XCTAssertEqual(ColorDistance.nearestIndex(of: (0, 0, 0.9), in: palette), 2)
        XCTAssertEqual(ColorDistance.nearestIndex(of: (0.5, 0.5, 0.5), in: [(0, 0, 0), (0, 0, 0)]), 0)
        XCTAssertNil(ColorDistance.nearestIndex(of: (0, 0, 0), in: []))
    }
}
