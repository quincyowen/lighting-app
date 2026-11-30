import XCTest
@testable import LightEngine

final class SlotFinderTests: XCTestCase {
    func testFirstFit() {
        XCTAssertEqual(SlotFinder.firstFit(cols: 4, rows: 3, occupied: [], width: 1, height: 1), [0, 0])
        XCTAssertEqual(SlotFinder.firstFit(cols: 4, rows: 3, occupied: [[0, 0, 2, 1]], width: 1, height: 1), [2, 0])
        XCTAssertEqual(SlotFinder.firstFit(cols: 4, rows: 3, occupied: [[0, 0, 2, 1], [3, 0, 1, 2]], width: 2, height: 2), [0, 1])
        XCTAssertEqual(SlotFinder.firstFit(cols: 4, rows: 3, occupied: [[0, 0, 2, 1], [3, 0, 1, 2], [0, 1, 1, 2]], width: 2, height: 2), [1, 1])
        XCTAssertEqual(SlotFinder.firstFit(cols: 4, rows: 3, occupied: [[0, 0, 4, 2], [9]], width: 4, height: 1), [0, 2])
    }

    func testNoSpace() {
        XCTAssertNil(SlotFinder.firstFit(cols: 2, rows: 2, occupied: [[0, 0, 2, 2]], width: 1, height: 1))
        XCTAssertNil(SlotFinder.firstFit(cols: 2, rows: 2, occupied: [], width: 3, height: 1))
        XCTAssertNil(SlotFinder.firstFit(cols: 2, rows: 2, occupied: [], width: 0, height: 1))
        XCTAssertEqual(SlotFinder.firstFit(cols: 2, rows: 2, occupied: [[0, 0, 0, 5]], width: 2, height: 2), [0, 0])
    }
}
