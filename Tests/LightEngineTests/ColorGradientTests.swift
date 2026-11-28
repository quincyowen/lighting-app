import XCTest
@testable import LightEngine

final class ColorGradientTests: XCTestCase {
    func testTwoStops() {
        let stops: [[Double]] = [[0, 1, 0, 0], [1, 0, 0, 1]]
        XCTAssertEqual(ColorGradient.sample(stops: stops, t: 0.25), [0.75, 0, 0.25])
        XCTAssertEqual(ColorGradient.sample(stops: stops, t: -1), [1, 0, 0])
        XCTAssertEqual(ColorGradient.sample(stops: stops, t: 2), [0, 0, 1])
    }

    func testUnsortedAndEmpty() {
        let stops: [[Double]] = [[0.5, 0, 1, 0], [0, 1, 0, 0], [1, 0, 0, 1], [0.7]]
        XCTAssertEqual(ColorGradient.sample(stops: stops, t: 0.75), [0, 0.5, 0.5])
        XCTAssertEqual(ColorGradient.sample(stops: [], t: 0.5), [0, 0, 0])
    }
}
