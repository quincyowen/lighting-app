import XCTest
@testable import LightEngine

final class NRPNParserTests: XCTestCase {
    func testNRPN() {
        var p = NRPNParser()
        XCTAssertNil(p.control(channel: 1, controller: 6, value: 10))
        XCTAssertNil(p.control(channel: 1, controller: 99, value: 1))
        XCTAssertNil(p.control(channel: 1, controller: 98, value: 2))
        XCTAssertNil(p.control(channel: 1, controller: 38, value: 5))
        XCTAssertEqual(p.control(channel: 1, controller: 6, value: 64), .nrpn(channel: 1, parameter: 130, value: 8192))
        XCTAssertEqual(p.control(channel: 1, controller: 38, value: 3), .nrpn(channel: 1, parameter: 130, value: 8195))
        XCTAssertEqual(p.control(channel: 1, controller: 38, value: 4), .nrpn(channel: 1, parameter: 130, value: 8196))
        XCTAssertNil(p.control(channel: 2, controller: 6, value: 64))
        XCTAssertNil(p.control(channel: 1, controller: 7, value: 64))
    }

    func testRPNAndNull() {
        var p = NRPNParser()
        _ = p.control(channel: 3, controller: 101, value: 0)
        _ = p.control(channel: 3, controller: 100, value: 0)
        XCTAssertEqual(p.control(channel: 3, controller: 6, value: 2), .rpn(channel: 3, parameter: 0, value: 256))
        _ = p.control(channel: 3, controller: 101, value: 127)
        XCTAssertNil(p.control(channel: 3, controller: 100, value: 127))
        XCTAssertNil(p.control(channel: 3, controller: 6, value: 2))
        _ = p.control(channel: 3, controller: 99, value: 0)
        XCTAssertNil(p.control(channel: 3, controller: 38, value: 1))
        _ = p.control(channel: 3, controller: 98, value: 9)
        XCTAssertEqual(p.control(channel: 3, controller: 6, value: 1), .nrpn(channel: 3, parameter: 9, value: 128))
    }
}
