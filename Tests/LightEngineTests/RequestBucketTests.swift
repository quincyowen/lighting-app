import XCTest
@testable import LightEngine

final class RequestBucketTests: XCTestCase {
    func testBurstThenRefill() {
        var b = RequestBucket(capacity: 2, refillPerSecond: 1)
        XCTAssertTrue(b.allow(at: 0))
        XCTAssertTrue(b.allow(at: 0))
        XCTAssertFalse(b.allow(at: 0))
        XCTAssertEqual(b.retryAfter(at: 0), 1, accuracy: 1e-9)
        XCTAssertFalse(b.allow(at: 0.5))
        XCTAssertEqual(b.retryAfter(at: 0.5), 0.5, accuracy: 1e-9)
        XCTAssertTrue(b.allow(at: 1.0))
        XCTAssertTrue(b.allow(at: 10))
        XCTAssertEqual(b.tokens, 1, accuracy: 1e-9)
    }

    func testEdges() {
        var b = RequestBucket(capacity: 1, refillPerSecond: 0)
        XCTAssertTrue(b.allow(at: 5))
        XCTAssertFalse(b.allow(at: 100))
        XCTAssertEqual(b.retryAfter(at: 100), .infinity)
        var c = RequestBucket(capacity: 3, refillPerSecond: 2)
        XCTAssertFalse(c.allow(at: 0, cost: 4))
        XCTAssertEqual(c.retryAfter(at: 0, cost: 4), .infinity)
        XCTAssertTrue(c.allow(at: 0, cost: 3))
        XCTAssertFalse(c.allow(at: -5))
        XCTAssertEqual(c.lastTime, 0)
    }
}
