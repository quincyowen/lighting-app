import XCTest
@testable import LightEngine

final class SampleStatsTests: XCTestCase {
    func testStats() {
        let v: [Double] = [15, 20, 35, 40, 50]
        XCTAssertEqual(SampleStats.mean(v), 32)
        XCTAssertEqual(SampleStats.median(v), 35)
        XCTAssertEqual(SampleStats.median([4, 1, 3, 2]), 2.5)
        XCTAssertEqual(SampleStats.percentile(v, 30), 20)
        XCTAssertEqual(SampleStats.percentile(v, 40), 20)
        XCTAssertEqual(SampleStats.percentile(v, 50), 35)
        XCTAssertEqual(SampleStats.percentile(v, 100), 50)
        XCTAssertEqual(SampleStats.percentile(v, 0), 15)
        XCTAssertEqual(SampleStats.percentile(v, 250), 50)
        XCTAssertNil(SampleStats.mean([]))
        XCTAssertNil(SampleStats.median([]))
        XCTAssertNil(SampleStats.percentile([], 50))
    }
}
