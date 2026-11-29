import XCTest
@testable import LightEngine

final class ClockTextTests: XCTestCase {
    func testFormat() {
        XCTAssertEqual(ClockText.format(seconds: 0), "0:00")
        XCTAssertEqual(ClockText.format(seconds: 5), "0:05")
        XCTAssertEqual(ClockText.format(seconds: 65), "1:05")
        XCTAssertEqual(ClockText.format(seconds: 600), "10:00")
        XCTAssertEqual(ClockText.format(seconds: 3599), "59:59")
        XCTAssertEqual(ClockText.format(seconds: 3600), "1:00:00")
        XCTAssertEqual(ClockText.format(seconds: 3725), "1:02:05")
        XCTAssertEqual(ClockText.format(seconds: -4), "0:00")
    }
}
