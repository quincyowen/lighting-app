import XCTest
@testable import LightEngine

final class IDListTextTests: XCTestCase {
    func testRuns() {
        XCTAssertEqual(IDListText.text([1, 2, 3, 4, 7, 9, 10]), "1-4, 7, 9-10")
        XCTAssertEqual(IDListText.text([3, 1, 2, 2]), "1-3")
        XCTAssertEqual(IDListText.text([1, 3, 5]), "1, 3, 5")
    }

    func testEdges() {
        XCTAssertEqual(IDListText.text([5]), "5")
        XCTAssertEqual(IDListText.text([]), "")
        XCTAssertEqual(IDListText.text([-2, -1, 4]), "-2--1, 4")
    }
}
