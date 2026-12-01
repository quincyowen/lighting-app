import XCTest
@testable import LightEngine

final class EMAFilterTests: XCTestCase {
    func testSmoothing() {
        var f = EMAFilter(timeConstant: 1)
        XCTAssertEqual(f.feed(0, dt: 0.1), 0)
        XCTAssertEqual(f.feed(1, dt: 1), 1 - exp(-1), accuracy: 1e-12)
        XCTAssertEqual(f.feed(5, dt: 0), 1 - exp(-1), accuracy: 1e-12)
        f.reset()
        XCTAssertNil(f.value)
        XCTAssertEqual(f.feed(0.3, dt: 1), 0.3)
        var raw = EMAFilter(timeConstant: 0)
        XCTAssertEqual(raw.feed(1, dt: 0.1), 1)
        XCTAssertEqual(raw.feed(0.2, dt: 0.1), 0.2)
    }
}
