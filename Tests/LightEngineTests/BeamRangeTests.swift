import XCTest
@testable import LightEngine

final class BeamRangeTests: XCTestCase {
    func testParse() {
        XCTAssertEqual(BeamRange.parse("1-2, 9-10"), [1, 2, 9, 10])
        XCTAssertEqual(BeamRange.parse(" 3,1-2 ,2"), [1, 2, 3])
        XCTAssertEqual(BeamRange.parse("5-3"), [3, 4, 5])
        XCTAssertEqual(BeamRange.parse("a, 4, -2, 0, , 1-2-3"), [4])
        XCTAssertEqual(BeamRange.parse(""), [])
    }

    func testFormat() {
        XCTAssertEqual(BeamRange.format([1, 2, 3, 7, 9, 10]), "1-3, 7, 9-10")
        XCTAssertEqual(BeamRange.format([4, 2, 2]), "2, 4")
        XCTAssertEqual(BeamRange.format([]), "")
        XCTAssertEqual(BeamRange.format(BeamRange.parse("10-12, 1")), "1, 10-12")
    }
}
