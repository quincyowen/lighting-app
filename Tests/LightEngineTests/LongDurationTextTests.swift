import XCTest
@testable import LightEngine

final class LongDurationTextTests: XCTestCase {
func testShortAndMinutes() {
        XCTAssertEqual(LongDurationText.text(seconds: 45), "45s")
        XCTAssertEqual(LongDurationText.text(seconds: 0), "0s")
        XCTAssertEqual(LongDurationText.text(seconds: 125), "2m 05s")
        XCTAssertEqual(LongDurationText.text(seconds: 59.6), "1m 00s")
    }

    func testHoursAndNegative() {
        XCTAssertEqual(LongDurationText.text(seconds: 3900), "1h 05m")
        XCTAssertEqual(LongDurationText.text(seconds: 7200), "2h 00m")
        XCTAssertEqual(LongDurationText.text(seconds: -5), "0s")
    }
}
