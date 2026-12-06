import XCTest
@testable import LightEngine

final class SemVerCompareTests: XCTestCase {
    func testParts() {
        XCTAssertEqual(SemVerCompare.parts("v1.2.10"), [1, 2, 10])
        XCTAssertEqual(SemVerCompare.parts("2.0.0-beta.1"), [2, 0, 0])
        XCTAssertEqual(SemVerCompare.parts("1.4+build7"), [1, 4])
        XCTAssertNil(SemVerCompare.parts("1..2"))
        XCTAssertNil(SemVerCompare.parts("x"))
        XCTAssertNil(SemVerCompare.parts(""))
    }

    func testCompare() {
        XCTAssertEqual(SemVerCompare.compare("1.2.10", "1.2.9"), 1)
        XCTAssertEqual(SemVerCompare.compare("1.2", "1.2.0"), 0)
        XCTAssertEqual(SemVerCompare.compare("1.0", "1.0.1"), -1)
        XCTAssertEqual(SemVerCompare.compare("V3", "2.9.9"), 1)
        XCTAssertNil(SemVerCompare.compare("a", "1"))
    }
}
