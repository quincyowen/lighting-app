import XCTest
@testable import LightEngine

final class TypeColorTests: XCTestCase {
    func testHash() {
        XCTAssertEqual(TypeColor.hash(""), 2166136261)
        XCTAssertEqual(TypeColor.hash("a"), 3826002220)
        XCTAssertEqual(TypeColor.hash("Moving Head"), 1374064387)
        XCTAssertEqual(TypeColor.hash("moving head"), TypeColor.hash("MOVING HEAD"))
        XCTAssertEqual(TypeColor.hash("LED PAR"), 49536025)
    }

    func testHue() {
        XCTAssertEqual(TypeColor.hue("Moving Head"), 187)
        XCTAssertEqual(TypeColor.hue("LED PAR"), 25)
        XCTAssertEqual(TypeColor.hue("a"), 340)
    }
}
