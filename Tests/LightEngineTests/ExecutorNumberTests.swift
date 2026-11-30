import XCTest
@testable import LightEngine

final class ExecutorNumberTests: XCTestCase {
    typealias A = ExecutorNumber.Address

    func testLabelAndParse() {
        XCTAssertEqual(ExecutorNumber.label(A(page: 2, executor: 115)), "2.115")
        XCTAssertEqual(ExecutorNumber.parse("2.115", currentPage: 1), A(page: 2, executor: 115))
        XCTAssertEqual(ExecutorNumber.parse(" 201 ", currentPage: 3), A(page: 3, executor: 201))
        XCTAssertNil(ExecutorNumber.parse("1.2.3", currentPage: 1))
        XCTAssertNil(ExecutorNumber.parse("0.5", currentPage: 1))
        XCTAssertNil(ExecutorNumber.parse("2.", currentPage: 1))
        XCTAssertNil(ExecutorNumber.parse("x", currentPage: 1))
        XCTAssertNil(ExecutorNumber.parse("5", currentPage: 0))
    }

    func testBank() {
        XCTAssertEqual(ExecutorNumber.bank(executor: 1, size: 15), 0)
        XCTAssertEqual(ExecutorNumber.bank(executor: 15, size: 15), 0)
        XCTAssertEqual(ExecutorNumber.bank(executor: 16, size: 15), 1)
        XCTAssertNil(ExecutorNumber.bank(executor: 0, size: 15))
        XCTAssertNil(ExecutorNumber.bank(executor: 4, size: 0))
    }
}
