import XCTest
@testable import LightEngine

final class UniformityTests: XCTestCase {
    func testRatios() {
        XCTAssertEqual(Uniformity.minOverAvg([400, 500, 600]), 0.8, accuracy: 1e-12)
        XCTAssertEqual(Uniformity.minOverAvg([300]), 1, accuracy: 1e-12)
        XCTAssertEqual(Uniformity.minOverAvg([0, 0]), 0)
        XCTAssertEqual(Uniformity.minOverAvg([]), 0)
        XCTAssertEqual(Uniformity.maxOverMin([400, 500, 600])!, 1.5, accuracy: 1e-12)
        XCTAssertNil(Uniformity.maxOverMin([0, 10]))
        XCTAssertNil(Uniformity.maxOverMin([]))
    }
}
