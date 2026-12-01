import XCTest
@testable import LightEngine

final class BPMTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(BPMText.text(120), "120.0 BPM")
        XCTAssertEqual(BPMText.text(128.44), "128.4 BPM")
        XCTAssertEqual(BPMText.text(nil), "-- BPM")
        XCTAssertEqual(BPMText.text(0), "-- BPM")
        XCTAssertEqual(BPMText.text(-5), "-- BPM")
        XCTAssertEqual(BPMText.text(.infinity), "-- BPM")
    }
}
