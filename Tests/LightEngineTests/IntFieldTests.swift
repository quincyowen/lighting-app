import XCTest
@testable import LightEngine

final class IntFieldTests: XCTestCase {
    func testParse() {
        XCTAssertEqual(IntField.parse(" 42 ", min: 1, max: 512), 42)
        XCTAssertEqual(IntField.parse("+7", min: 1, max: 512), 7)
        XCTAssertEqual(IntField.parse("-3", min: -10, max: 10), -3)
        XCTAssertEqual(IntField.parse("512", min: 1, max: 512), 512)
        XCTAssertNil(IntField.parse("513", min: 1, max: 512))
        XCTAssertNil(IntField.parse("0", min: 1, max: 512))
        XCTAssertNil(IntField.parse("4.5", min: 1, max: 512))
        XCTAssertNil(IntField.parse("12a", min: 1, max: 512))
        XCTAssertNil(IntField.parse("", min: 1, max: 512))
        XCTAssertNil(IntField.parse("5", min: 10, max: 1))
    }
}
