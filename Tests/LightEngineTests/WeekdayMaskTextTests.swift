import XCTest
@testable import LightEngine

final class WeekdayMaskTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(WeekdayMaskText.text([false, true, true, true, true, true, false]), "Weekdays")
        XCTAssertEqual(WeekdayMaskText.text([true, false, false, false, false, false, true]), "Weekends")
        XCTAssertEqual(WeekdayMaskText.text([true, false, false, true, false, false, false]), "Sun, Wed")
        XCTAssertEqual(WeekdayMaskText.text([true, true, true, true, true, true, false]), "Sun, Mon, Tue, Wed, Thu, Fri")
        XCTAssertEqual(WeekdayMaskText.text([Bool](repeating: true, count: 7)), "Every day")
        XCTAssertEqual(WeekdayMaskText.text([Bool](repeating: false, count: 7)), "Never")
        XCTAssertEqual(WeekdayMaskText.text([false, false, false, false, false, false, true]), "Sat")
        XCTAssertEqual(WeekdayMaskText.text([true, true]), "")
    }
}
