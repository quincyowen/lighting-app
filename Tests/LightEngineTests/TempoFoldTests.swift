import XCTest
@testable import LightEngine

final class TempoFoldTests: XCTestCase {
    func testFolded() {
        XCTAssertEqual(TempoFold.folded(60), 120)
        XCTAssertEqual(TempoFold.folded(300), 150)
        XCTAssertEqual(TempoFold.folded(160), 80)
        XCTAssertEqual(TempoFold.folded(81), 81)
        XCTAssertEqual(TempoFold.folded(40), 80)
        XCTAssertEqual(TempoFold.folded(50, low: 90, high: 200), 100)
        XCTAssertNil(TempoFold.folded(0))
        XCTAssertNil(TempoFold.folded(100, low: 80, high: 150))
    }

    func testNearest() {
        XCTAssertEqual(TempoFold.nearest(64, to: 120), 128)
        XCTAssertEqual(TempoFold.nearest(240, to: 128), 120)
        XCTAssertEqual(TempoFold.nearest(100, to: 100), 100)
        XCTAssertEqual(TempoFold.nearest(100, to: 125), 100)
        XCTAssertEqual(TempoFold.nearest(100, to: 75), 50)
        XCTAssertNil(TempoFold.nearest(-1, to: 120))
    }
}
