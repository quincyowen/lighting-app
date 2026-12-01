import XCTest
@testable import LightEngine

final class LatencyStatsTests: XCTestCase {
    func testText() {
        XCTAssertEqual(LatencyStats.text([1.0, 3.0, nil, 2.0]), "min 1.0 / avg 2.0 / max 3.0 ms, jitter 1.5 ms, 25% loss")
        XCTAssertEqual(LatencyStats.text([5.0]), "min 5.0 / avg 5.0 / max 5.0 ms, jitter 0.0 ms, 0% loss")
        XCTAssertEqual(LatencyStats.text([nil, nil]), "no replies (100% loss)")
        XCTAssertEqual(LatencyStats.text([]), "no samples")
        XCTAssertEqual(LatencyStats.text([1.0, nil, nil]), "min 1.0 / avg 1.0 / max 1.0 ms, jitter 0.0 ms, 67% loss")
        XCTAssertEqual(LatencyStats.text([0.4, 0.6, 12.0, 0.5]), "min 0.4 / avg 3.4 / max 12.0 ms, jitter 7.7 ms, 0% loss")
    }
}
