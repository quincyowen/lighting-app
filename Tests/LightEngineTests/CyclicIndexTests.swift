import XCTest
@testable import LightEngine

final class CyclicIndexTests: XCTestCase {
    func testWrap() {
        XCTAssertEqual(CyclicIndex.next(4, count: 5), 0)
        XCTAssertEqual(CyclicIndex.previous(0, count: 5), 4)
        XCTAssertEqual(CyclicIndex.offset(2, by: -13, count: 5), 4)
        XCTAssertEqual(CyclicIndex.offset(2, by: 13, count: 5), 0)
        XCTAssertEqual(CyclicIndex.distance(from: 4, to: 1, count: 5), 2)
        XCTAssertEqual(CyclicIndex.distance(from: 1, to: 4, count: 5), 3)
        XCTAssertEqual(CyclicIndex.next(3, count: 0), 0)
    }
}
