import XCTest
@testable import LightEngine

final class NextIPTests: XCTestCase {
    func testNext() {
        XCTAssertEqual(NextIP.next(after: "2.0.0.10", count: 3), ["2.0.0.11", "2.0.0.12", "2.0.0.13"])
        XCTAssertEqual(NextIP.next(after: " 10.1.2.253 ", count: 1), ["10.1.2.254"])
        XCTAssertNil(NextIP.next(after: "10.1.2.253", count: 2))
        XCTAssertEqual(NextIP.next(after: "2.0.0.10", count: 0), [])
        XCTAssertNil(NextIP.next(after: "bad", count: 1))
        XCTAssertNil(NextIP.next(after: "2.0.0.300", count: 1))
    }
}
