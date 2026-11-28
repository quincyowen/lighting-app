import XCTest
@testable import LightEngine

final class MatrixWiringTests: XCTestCase {
    func testIndex() {
        XCTAssertEqual(MatrixWiring.index(x: 0, y: 0, width: 4, serpentine: false), 0)
        XCTAssertEqual(MatrixWiring.index(x: 3, y: 1, width: 4, serpentine: false), 7)
        XCTAssertEqual(MatrixWiring.index(x: 3, y: 1, width: 4, serpentine: true), 4)
        XCTAssertEqual(MatrixWiring.index(x: 0, y: 1, width: 4, serpentine: true), 7)
        XCTAssertEqual(MatrixWiring.index(x: 2, y: 2, width: 0, serpentine: true), 0)
    }

    func testPosition() {
        XCTAssertEqual(MatrixWiring.position(index: 4, width: 4, serpentine: true), [3, 1])
        XCTAssertEqual(MatrixWiring.position(index: 6, width: 4, serpentine: false), [2, 1])
        XCTAssertEqual(MatrixWiring.position(index: 9, width: 4, serpentine: true), [1, 2])
        XCTAssertEqual(MatrixWiring.position(index: 3, width: 0, serpentine: false), [0, 0])
    }
}
