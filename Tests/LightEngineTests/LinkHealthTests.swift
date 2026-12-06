import XCTest
@testable import LightEngine

final class LinkHealthTests: XCTestCase {
    func testLifecycle() {
        var h = LinkHealth(staleAfter: 2, offlineAfter: 5)
        XCTAssertEqual(h.status, .offline)
        h.connectStarted(); XCTAssertEqual(h.status, .connecting)
        h.tick(at: 10); XCTAssertEqual(h.status, .connecting)
        h.messageReceived(at: 10); XCTAssertEqual(h.status, .live)
        h.tick(at: 11); XCTAssertEqual(h.status, .live)
        h.tick(at: 12.5); XCTAssertEqual(h.status, .stale)
        h.messageReceived(at: 13); XCTAssertEqual(h.status, .live)
        h.tick(at: 18); XCTAssertEqual(h.status, .offline); XCTAssertEqual(h.dropCount, 1)
        h.tick(at: 30); XCTAssertEqual(h.status, .offline); XCTAssertEqual(h.dropCount, 1)
        h.disconnected(); XCTAssertEqual(h.dropCount, 1)
        XCTAssertEqual(h.lastSeen, 13)
    }

    func testDisconnectAndClamp() {
        var h = LinkHealth(staleAfter: 3, offlineAfter: 1)
        XCTAssertEqual(h.offlineAfter, 3)
        h.messageReceived(at: 0)
        h.connectStarted(); XCTAssertEqual(h.status, .live)
        h.disconnected(); XCTAssertEqual(h.status, .offline); XCTAssertEqual(h.dropCount, 1)
        h.connectStarted(); XCTAssertEqual(h.status, .connecting)
        h.disconnected(); XCTAssertEqual(h.dropCount, 2)
    }
}
