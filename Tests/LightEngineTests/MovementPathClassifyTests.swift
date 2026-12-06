import XCTest
@testable import LightEngine

final class MovementPathClassifyTests: XCTestCase {
    func ring(_ n: Int, _ f: (Double) -> [Double]) -> [[Double]] {
        (0..<n).map { f(Double($0) / Double(n) * 2 * Double.pi) }
    }

    func testCircleAndFigure8() {
        XCTAssertEqual(MovementPathClassify.classify(points: ring(16) { [0.5 + 0.2 * cos($0), 0.5 + 0.2 * sin($0)] }), "moveCircle")
        XCTAssertEqual(MovementPathClassify.classify(points: ring(16) { [0.5 + 0.3 * sin($0), 0.5 + 0.15 * sin(2 * $0)] }), "moveFigure8")
    }

    func testSweeps() {
        XCTAssertEqual(MovementPathClassify.classify(points: [[0, 0.5], [0.5, 0.52], [1, 0.5]]), "movePanSweep")
        XCTAssertEqual(MovementPathClassify.classify(points: [[0.3, 0], [0.31, 0.5], [0.3, 1]]), "moveTiltSweep")
    }

    func testRejects() {
        XCTAssertNil(MovementPathClassify.classify(points: [[0, 0], [1, 1]]))
        XCTAssertNil(MovementPathClassify.classify(points: [[0.5, 0.5], [0.5, 0.5], [0.5, 0.5]]))
        XCTAssertNil(MovementPathClassify.classify(points: [[0], [1], [2, 3]]))
    }
}
