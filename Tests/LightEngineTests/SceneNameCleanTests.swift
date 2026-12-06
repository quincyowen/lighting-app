import XCTest
@testable import LightEngine

final class SceneNameCleanTests: XCTestCase {
func testCleanup() {
        XCTAssertEqual(SceneNameClean.clean("  Walk \n In\t Song  ", maxLength: 40), "Walk In Song")
        XCTAssertEqual(SceneNameClean.clean("A\u{07}B", maxLength: 40), "AB")
        XCTAssertEqual(SceneNameClean.clean("Chorus  2", maxLength: 0), "Chorus 2")
    }

    func testLengthAndFallback() {
        XCTAssertEqual(SceneNameClean.clean("Worship Set Opener", maxLength: 8), "Worship")
        XCTAssertEqual(SceneNameClean.clean("Worship Set Opener", maxLength: 7), "Worship")
        XCTAssertEqual(SceneNameClean.clean("   \n ", maxLength: 10), "Untitled")
        XCTAssertEqual(SceneNameClean.clean("", maxLength: 10), "Untitled")
    }
}
