import XCTest
@testable import LightEngine

final class ArtNetSequenceNextTests: XCTestCase {
    func testCounts() {
        XCTAssertEqual(ArtNetSequenceNext.next(1), 2)
        XCTAssertEqual(ArtNetSequenceNext.next(254), 255)
    }

    func testWraps() {
        XCTAssertEqual(ArtNetSequenceNext.next(255), 1)
        XCTAssertEqual(ArtNetSequenceNext.next(0), 1)
        XCTAssertEqual(ArtNetSequenceNext.next(300), 1)
    }
}
