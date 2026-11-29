import XCTest
@testable import LightEngine

final class SACNSequenceTests: XCTestCase {
    func testOrdering() {
        var s = SACNSequence()
        XCTAssertTrue(s.accept(source: "a", sequence: 10))
        XCTAssertTrue(s.accept(source: "a", sequence: 11))
        XCTAssertFalse(s.accept(source: "a", sequence: 11))
        XCTAssertFalse(s.accept(source: "a", sequence: 5))
        XCTAssertFalse(s.accept(source: "a", sequence: 250))
        XCTAssertTrue(s.accept(source: "a", sequence: 12))
        XCTAssertTrue(s.accept(source: "b", sequence: 3))
    }

    func testWrapAndBigJumpBack() {
        var s = SACNSequence()
        XCTAssertTrue(s.accept(source: "w", sequence: 255))
        XCTAssertTrue(s.accept(source: "w", sequence: 0))
        XCTAssertTrue(s.accept(source: "c", sequence: 100))
        XCTAssertTrue(s.accept(source: "c", sequence: 80))
        XCTAssertFalse(s.accept(source: "c", sequence: 61))
        XCTAssertTrue(s.accept(source: "c", sequence: 60))
    }

    func testReset() {
        var s = SACNSequence()
        XCTAssertTrue(s.accept(source: "a", sequence: 50))
        XCTAssertFalse(s.accept(source: "a", sequence: 49))
        s.reset(source: "a")
        XCTAssertTrue(s.accept(source: "a", sequence: 49))
    }
}
