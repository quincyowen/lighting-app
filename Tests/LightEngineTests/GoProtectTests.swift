import XCTest
@testable import LightEngine

final class GoProtectTests: XCTestCase {
    func testWindow() {
        var g = GoProtect(window: 0.5)
        XCTAssertTrue(g.press(at: 10))
        XCTAssertFalse(g.press(at: 10.2))
        XCTAssertFalse(g.press(at: 10.49))
        XCTAssertTrue(g.press(at: 10.5))
        XCTAssertTrue(g.press(at: 11.2))
        XCTAssertFalse(g.press(at: 11.0))
    }

    func testZeroWindow() {
        var g = GoProtect(window: -1)
        XCTAssertTrue(g.press(at: 1))
        XCTAssertTrue(g.press(at: 1))
        XCTAssertFalse(g.press(at: 0.5))
    }
}
