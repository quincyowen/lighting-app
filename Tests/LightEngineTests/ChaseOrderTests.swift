import XCTest
@testable import LightEngine

final class ChaseOrderTests: XCTestCase {
    func testPingPong() {
        XCTAssertEqual(ChaseOrder.pingPong(count: 4), [0, 1, 2, 3, 2, 1])
        XCTAssertEqual(ChaseOrder.pingPong(count: 2), [0, 1])
        XCTAssertEqual(ChaseOrder.pingPong(count: 1), [0])
        XCTAssertEqual(ChaseOrder.pingPong(count: 0), [])
    }

    func testCenterOutAndOutsideIn() {
        XCTAssertEqual(ChaseOrder.centerOut(count: 5), [[2], [1, 3], [0, 4]])
        XCTAssertEqual(ChaseOrder.centerOut(count: 4), [[1, 2], [0, 3]])
        XCTAssertEqual(ChaseOrder.centerOut(count: 1), [[0]])
        XCTAssertEqual(ChaseOrder.centerOut(count: 0), [])
        XCTAssertEqual(ChaseOrder.outsideIn(count: 5), [[0, 4], [1, 3], [2]])
    }
}
