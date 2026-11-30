import XCTest
@testable import LightEngine

final class IDRenumberTests: XCTestCase {
    func testSkipsTakenButNotSelected() {
        XCTAssertEqual(IDRenumber.renumber([5, 3, 9], start: 101, step: 1, taken: [102, 3]), [5: 101, 3: 103, 9: 104])
        XCTAssertEqual(IDRenumber.renumber([1, 2], start: 1, step: 1, taken: [1, 2]), [1: 1, 2: 2])
    }

    func testStep() {
        XCTAssertEqual(IDRenumber.renumber([1, 2], start: 100, step: 10, taken: [110]), [1: 100, 2: 120])
        XCTAssertEqual(IDRenumber.renumber([1, 2], start: 5, step: 0, taken: []), [1: 5, 2: 6])
    }

    func testDuplicatesAndEmpty() {
        XCTAssertEqual(IDRenumber.renumber([7, 7, 8], start: 1, step: 1, taken: [2]), [7: 1, 8: 3])
        XCTAssertEqual(IDRenumber.renumber([], start: 1, step: 1, taken: []), [:])
    }
}
