import XCTest
@testable import LightEngine

final class RefreshTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(RefreshText.text(hz: 44), "44 Hz (22.7 ms)")
        XCTAssertEqual(RefreshText.text(hz: 30), "30 Hz (33.3 ms)")
        XCTAssertEqual(RefreshText.text(hz: 40), "40 Hz (25.0 ms)")
        XCTAssertEqual(RefreshText.text(hz: 0), "--")
        XCTAssertEqual(RefreshText.text(hz: .infinity), "--")
    }
}
