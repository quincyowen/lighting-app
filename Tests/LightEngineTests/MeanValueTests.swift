import XCTest
@testable import LightEngine

final class MeanValueTests: XCTestCase {
    func testMean() {
        XCTAssertEqual(MeanValue.mean([1, 2, 3, 4]) ?? -1, 2.5, accuracy: 1e-12)
        XCTAssertEqual(MeanValue.mean([5]) ?? -1, 5, accuracy: 1e-12)
        XCTAssertEqual(MeanValue.mean([1, .nan, 3, .infinity]) ?? -1, 2, accuracy: 1e-12)
    }

    func testEmpty() {
        XCTAssertNil(MeanValue.mean([]))
        XCTAssertNil(MeanValue.mean([.nan, -.infinity]))
    }
}
