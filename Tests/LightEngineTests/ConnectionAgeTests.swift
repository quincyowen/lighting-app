import XCTest
@testable import LightEngine

final class ConnectionAgeTests: XCTestCase {
    func testLive() {
        XCTAssertEqual(ConnectionAge.text(secondsSinceLastSeen: nil, liveWithin: 2), "Never connected")
        XCTAssertEqual(ConnectionAge.text(secondsSinceLastSeen: 0.5, liveWithin: 2), "Live")
        XCTAssertEqual(ConnectionAge.text(secondsSinceLastSeen: -3, liveWithin: 2), "Live")
    }

    func testAges() {
        XCTAssertEqual(ConnectionAge.text(secondsSinceLastSeen: 5.9, liveWithin: 2), "5s ago")
        XCTAssertEqual(ConnectionAge.text(secondsSinceLastSeen: 125, liveWithin: 2), "2m ago")
        XCTAssertEqual(ConnectionAge.text(secondsSinceLastSeen: 7300, liveWithin: 2), "2h ago")
        XCTAssertEqual(ConnectionAge.text(secondsSinceLastSeen: 200000, liveWithin: 2), "2d ago")
    }
}
