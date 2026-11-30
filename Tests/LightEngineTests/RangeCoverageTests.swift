import XCTest
@testable import LightEngine

final class RangeCoverageTests: XCTestCase {
    private func r(_ name: String, _ a: Int, _ b: Int) -> CapabilityRange { CapabilityRange(name: name, dmxFrom: a, dmxTo: b) }

    func testFullCoverage() {
        let ranges = [r("A", 0, 9), r("B", 10, 127), r("C", 128, 255)]
        XCTAssertEqual(RangeCoverage.gaps(ranges), [])
        XCTAssertEqual(RangeCoverage.overlaps(ranges), [])
    }

    func testGaps() {
        XCTAssertEqual(RangeCoverage.gaps([r("A", 5, 9), r("B", 20, 255)]), [[0, 4], [10, 19]])
        XCTAssertEqual(RangeCoverage.gaps([]), [[0, 255]])
        XCTAssertEqual(RangeCoverage.gaps([r("A", 0, 254), r("Bad", 255, 3)]), [[255, 255]])
    }

    func testOverlaps() {
        let ranges = [r("A", 0, 100), r("B", 90, 200), r("C", 150, 255), r("D", 300, 400), r("E", 100, 100)]
        XCTAssertEqual(RangeCoverage.overlaps(ranges), ["A/B", "A/E", "B/C", "B/E"])
        XCTAssertEqual(RangeCoverage.gaps(ranges), [])
    }
}
