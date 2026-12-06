import XCTest
@testable import LightEngine

final class ExclusiveButtonsTests: XCTestCase {
    func testExclusive() {
        XCTAssertEqual(ExclusiveButtons.press("b", active: ["a"], group: ["a", "b", "c"]), ["b"])
        XCTAssertEqual(ExclusiveButtons.press("b", active: ["x", "a"], group: ["a", "b"]), ["x", "b"])
        XCTAssertEqual(ExclusiveButtons.press("c", active: ["a", "y", "b"], group: ["a", "b", "c"]), ["y", "c"])
    }

    func testToggleAndNonExclusive() {
        XCTAssertEqual(ExclusiveButtons.press("a", active: ["a", "x"], group: ["a", "b"]), ["x"])
        XCTAssertEqual(ExclusiveButtons.press("z", active: ["a"], group: []), ["a", "z"])
        XCTAssertEqual(ExclusiveButtons.press("z", active: [], group: ["z"]), ["z"])
    }
}
