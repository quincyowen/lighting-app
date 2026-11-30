import XCTest
@testable import LightEngine

final class CueInsertNumberTests: XCTestCase {
    func testBetween() {
        XCTAssertEqual(CueInsertNumber.number(after: 1, before: 2), 1.5)
        XCTAssertEqual(CueInsertNumber.number(after: 1.5, before: 2), 1.6)
        XCTAssertEqual(CueInsertNumber.number(after: 1, before: 1.1), 1.05)
        XCTAssertEqual(CueInsertNumber.number(after: 0.7, before: 0.8), 0.75)
        XCTAssertEqual(CueInsertNumber.number(after: 1.9, before: 2), 1.95)
        XCTAssertEqual(CueInsertNumber.number(after: 1, before: 5), 2)
    }

    func testEnds() {
        XCTAssertEqual(CueInsertNumber.number(after: 3, before: nil), 4)
        XCTAssertEqual(CueInsertNumber.number(after: 2.5, before: nil), 3)
        XCTAssertNil(CueInsertNumber.number(after: 1, before: 1.001))
        XCTAssertNil(CueInsertNumber.number(after: 2, before: 1))
    }
}
