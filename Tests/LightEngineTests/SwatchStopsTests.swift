import XCTest
@testable import LightEngine

final class SwatchStopsTests: XCTestCase {
    typealias C = SwatchStops.RGB

    func testDistinct() {
        let red = C(r: 1, g: 0, b: 0), nearRed = C(r: 0.99, g: 0.01, b: 0), blue = C(r: 0, g: 0, b: 1), white = C(r: 1, g: 1, b: 1)
        XCTAssertEqual(SwatchStops.distinct([red, nearRed, blue, red, white], maxStops: 4), [red, blue, white])
        XCTAssertEqual(SwatchStops.distinct([red, nearRed, blue, white], maxStops: 2), [red, blue])
        XCTAssertEqual(SwatchStops.distinct([red, nearRed], maxStops: 4, tolerance: 0.001), [red, nearRed])
        XCTAssertEqual(SwatchStops.distinct([red], maxStops: 0), [])
    }

    func testPositions() {
        XCTAssertEqual(SwatchStops.positions(0), [])
        XCTAssertEqual(SwatchStops.positions(1), [0.5])
        XCTAssertEqual(SwatchStops.positions(3), [0, 0.5, 1])
        XCTAssertEqual(SwatchStops.positions(5), [0, 0.25, 0.5, 0.75, 1])
    }
}
