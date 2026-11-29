import XCTest
@testable import LightEngine

final class OSCArgValueTests: XCTestCase {
    func testDouble() {
        XCTAssertEqual(OSCArgValue.double(.int(3)), 3)
        XCTAssertEqual(OSCArgValue.double(.float(0.25)), 0.25)
        XCTAssertEqual(OSCArgValue.double(.bool(true)), 1)
        XCTAssertEqual(OSCArgValue.double(.string(" 0.5 ")), 0.5)
        XCTAssertNil(OSCArgValue.double(.string("half")))
    }

    func testBool() {
        XCTAssertEqual(OSCArgValue.bool(.int(0)), false)
        XCTAssertEqual(OSCArgValue.bool(.int(-2)), true)
        XCTAssertEqual(OSCArgValue.bool(.float(0.5)), true)
        XCTAssertEqual(OSCArgValue.bool(.float(0.49)), false)
        XCTAssertEqual(OSCArgValue.bool(.string(" ON ")), true)
        XCTAssertEqual(OSCArgValue.bool(.string("no")), false)
        XCTAssertNil(OSCArgValue.bool(.string("maybe")))
    }
}
