import XCTest
@testable import LightEngine

final class TrailingNumberTests: XCTestCase {
    func testFound() {
        XCTAssertEqual(TrailingNumber.number("Gobo 12"), 12)
        XCTAssertEqual(TrailingNumber.number("Wash3"), 3)
        XCTAssertEqual(TrailingNumber.number(" 42 "), 42)
        XCTAssertEqual(TrailingNumber.number("Spot 007"), 7)
    }

    func testMissing() {
        XCTAssertNil(TrailingNumber.number("Wash"))
        XCTAssertNil(TrailingNumber.number("A1B"))
        XCTAssertNil(TrailingNumber.number(""))
        XCTAssertNil(TrailingNumber.number("x1234567890"))
    }
}
