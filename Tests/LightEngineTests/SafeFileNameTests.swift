import XCTest
@testable import LightEngine

final class SafeFileNameTests: XCTestCase {
    func testMake() {
        XCTAssertEqual(SafeFileName.make("Easter: Sunday/2026"), "Easter- Sunday-2026")
        XCTAssertEqual(SafeFileName.make("  ..hidden.. "), "hidden")
        XCTAssertEqual(SafeFileName.make("???"), "---")
        XCTAssertEqual(SafeFileName.make("a\\b|c"), "a-b-c")
        XCTAssertEqual(SafeFileName.make(""), "Untitled")
        XCTAssertEqual(SafeFileName.make(" . "), "Untitled")
        XCTAssertEqual(SafeFileName.make(String(repeating: "a", count: 150)).count, 100)
    }
}
