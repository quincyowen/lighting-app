import XCTest
@testable import LightEngine

final class BackoffTests: XCTestCase {
    func testDelay() {
        XCTAssertEqual(Backoff.delay(attempt: 1, base: 0.5, cap: 10), 0.5)
        XCTAssertEqual(Backoff.delay(attempt: 3, base: 0.5, cap: 10), 2)
        XCTAssertEqual(Backoff.delay(attempt: 10, base: 0.5, cap: 10), 10)
        XCTAssertEqual(Backoff.delay(attempt: 1000, base: 1, cap: 30), 30)
        XCTAssertEqual(Backoff.delay(attempt: 0, base: 1, cap: 30), 0)
        XCTAssertEqual(Backoff.delay(attempt: 2, base: -1, cap: 5), 0)
        XCTAssertEqual(Backoff.delay(attempt: 2, base: 1, cap: -5), 0)
    }
}
