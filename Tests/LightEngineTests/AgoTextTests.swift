import XCTest
@testable import LightEngine

final class AgoTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(AgoText.text(seconds: 10), "just now")
        XCTAssertEqual(AgoText.text(seconds: -44), "just now")
        XCTAssertEqual(AgoText.text(seconds: 60), "1 min ago")
        XCTAssertEqual(AgoText.text(seconds: 300), "5 min ago")
        XCTAssertEqual(AgoText.text(seconds: -300), "in 5 min")
        XCTAssertEqual(AgoText.text(seconds: 4000), "1 hour ago")
        XCTAssertEqual(AgoText.text(seconds: 7200), "2 hours ago")
        XCTAssertEqual(AgoText.text(seconds: 90000), "1 day ago")
        XCTAssertEqual(AgoText.text(seconds: -260000), "in 3 days")
    }
}
