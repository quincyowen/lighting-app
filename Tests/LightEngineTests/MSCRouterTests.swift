import XCTest
@testable import LightEngine

final class MSCRouterTests: XCTestCase {
    func m(_ dev: UInt8, _ cmd: MSCCommand, _ cue: String?, _ list: String?) -> MSCMessage {
        MSCMessage(deviceID: dev, format: 1, command: cmd, cue: cue, list: list)
    }

    func testRoutes() {
        XCTAssertEqual(MSCRouter.route(m(1, .go, "5", "2"), myDeviceID: 1), .go(cue: "5", list: "2"))
        XCTAssertEqual(MSCRouter.route(m(0x7F, .go, nil, nil), myDeviceID: 3), .go(cue: nil, list: nil))
        XCTAssertEqual(MSCRouter.route(m(1, .stop, "5", "2"), myDeviceID: 1), .stop(list: "2"))
        XCTAssertEqual(MSCRouter.route(m(1, .resume, nil, nil), myDeviceID: 1), .resume(list: nil))
        XCTAssertEqual(MSCRouter.route(m(1, .allOff, nil, nil), myDeviceID: 1), .allOff)
    }

    func testIgnored() {
        XCTAssertEqual(MSCRouter.route(m(2, .go, "5", nil), myDeviceID: 1), .ignore)
        XCTAssertEqual(MSCRouter.route(m(1, .load, "5", nil), myDeviceID: 1), .ignore)
        XCTAssertEqual(MSCRouter.route(m(1, .reset, nil, nil), myDeviceID: 1), .ignore)
    }
}
