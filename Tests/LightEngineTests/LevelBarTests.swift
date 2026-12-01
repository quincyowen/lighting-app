import XCTest
@testable import LightEngine

final class LevelBarTests: XCTestCase {
    func testBar() {
        XCTAssertEqual(LevelBar.bar(0.5, width: 10), "█████░░░░░")
        XCTAssertEqual(LevelBar.bar(1, width: 4), "████")
        XCTAssertEqual(LevelBar.bar(0, width: 3), "░░░")
        XCTAssertEqual(LevelBar.bar(0.26, width: 10), "███░░░░░░░")
        XCTAssertEqual(LevelBar.bar(2, width: 2), "██")
        XCTAssertEqual(LevelBar.bar(-1, width: 2), "░░")
        XCTAssertEqual(LevelBar.bar(0.5, width: 0), "")
    }
}
