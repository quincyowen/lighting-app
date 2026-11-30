import XCTest
@testable import LightEngine

final class CableRunTests: XCTestCase {
    private let stock: [Double] = [25, 1, 3, 5, 10, 15, 20, 50, -2]

    func testLength() {
        XCTAssertEqual(CableRun.length([[0, 0], [3, 4], [3, 4, 12]]), 17, accuracy: 1e-9)
        XCTAssertEqual(CableRun.length([[0, 0], [9], [0, 2]]), 2, accuracy: 1e-9)
        XCTAssertEqual(CableRun.length([[1, 1]]), 0)
    }

    func testSingleCable() {
        XCTAssertEqual(CableRun.cables(needed: 12, stock: stock), [15])
        XCTAssertEqual(CableRun.cables(needed: 50, stock: stock), [50])
        XCTAssertEqual(CableRun.cables(needed: 0.2, stock: stock), [1])
    }

    func testCombinationsAndEdges() {
        XCTAssertEqual(CableRun.cables(needed: 60, stock: stock), [50, 10])
        XCTAssertEqual(CableRun.cables(needed: 101, stock: stock), [50, 50, 1])
        XCTAssertEqual(CableRun.cables(needed: 17 * 1.1, stock: stock), [20])
        XCTAssertEqual(CableRun.cables(needed: 0, stock: stock), [])
        XCTAssertEqual(CableRun.cables(needed: 5, stock: []), [])
    }
}
