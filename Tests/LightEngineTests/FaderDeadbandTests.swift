import XCTest
@testable import LightEngine

final class FaderDeadbandTests: XCTestCase {
    func testFilter() {
        var f = FaderDeadband(threshold: 0.05)
        XCTAssertEqual(f.feed(0.5), 0.5)
        XCTAssertNil(f.feed(0.52))
        XCTAssertNil(f.feed(0.5))
        XCTAssertEqual(f.feed(0.56), 0.56)
        XCTAssertNil(f.feed(0.53))
        XCTAssertEqual(f.feed(0.97), 0.97)
        XCTAssertEqual(f.feed(1.2), 1)
        XCTAssertNil(f.feed(1))
        var g = FaderDeadband(threshold: 0.5)
        XCTAssertEqual(g.feed(0.01), 0.01)
        XCTAssertEqual(g.feed(-1), 0)
    }
}
