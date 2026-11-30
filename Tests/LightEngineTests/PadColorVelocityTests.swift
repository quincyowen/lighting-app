import XCTest
@testable import LightEngine

final class PadColorVelocityTests: XCTestCase {
    func testColours() {
        XCTAssertEqual(PadColorVelocity.velocity(red: 1, green: 0, blue: 0, blink: false), 3)
        XCTAssertEqual(PadColorVelocity.velocity(red: 0, green: 0.8, blue: 0.2, blink: false), 1)
        XCTAssertEqual(PadColorVelocity.velocity(red: 1, green: 0.6, blue: 0, blink: false), 5)
        XCTAssertEqual(PadColorVelocity.velocity(red: 1, green: 0.4, blue: 0, blink: true), 4)
        XCTAssertEqual(PadColorVelocity.velocity(red: 0, green: 0, blue: 1, blink: false), 1)
        XCTAssertEqual(PadColorVelocity.velocity(red: 1, green: 1, blue: 1, blink: true), 6)
    }

    func testOff() {
        XCTAssertEqual(PadColorVelocity.velocity(red: 0.05, green: 0.09, blue: 0, blink: true), 0)
        XCTAssertEqual(PadColorVelocity.velocity(red: -1, green: -1, blue: -1, blink: false), 0)
    }

    func testNames() {
        XCTAssertEqual((0...7).map(PadColorVelocity.name),
                       ["off", "green", "green blink", "red", "red blink", "yellow", "yellow blink", "unknown"])
    }
}
