import XCTest
@testable import LightEngine

final class MiddleTruncateTests: XCTestCase {
    func testTruncate() {
        XCTAssertEqual(MiddleTruncate.truncate("Front Wash Left", max: 9), "Fron…Left")
        XCTAssertEqual(MiddleTruncate.truncate("abcdef", max: 6), "abcdef")
        XCTAssertEqual(MiddleTruncate.truncate("abcdef", max: 5), "ab…ef")
        XCTAssertEqual(MiddleTruncate.truncate("abcdef", max: 4), "ab…f")
        XCTAssertEqual(MiddleTruncate.truncate("abcdef", max: 1), "…")
        XCTAssertEqual(MiddleTruncate.truncate("abcdef", max: 0), "")
        XCTAssertEqual(MiddleTruncate.truncate("", max: 0), "")
    }
}
