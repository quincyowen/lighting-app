import XCTest
@testable import LightEngine

final class EmitterSolveTests: XCTestCase {
    let red: [Double] = [41.24, 21.26, 1.93]
    let green: [Double] = [35.76, 71.52, 11.92]
    let blue: [Double] = [18.05, 7.22, 95.05]

    func testXYZ() {
        let w = EmitterSolve.xyz(x: 0.3127, y: 0.3290, luminance: 100)!
        XCTAssertEqual(w[0], 95.045, accuracy: 0.01)
        XCTAssertEqual(w[1], 100, accuracy: 1e-12)
        XCTAssertEqual(w[2], 108.906, accuracy: 0.01)
        XCTAssertNil(EmitterSolve.xyz(x: 0.3, y: 0, luminance: 1))
    }

    func testLevels() {
        let target = (0..<3).map { 0.2 * red[$0] + 0.5 * green[$0] + 0.3 * blue[$0] }
        let l = EmitterSolve.levels(emitters: [red, green, blue], target: target)!
        XCTAssertEqual(l[0], 0.2, accuracy: 1e-9)
        XCTAssertEqual(l[1], 0.5, accuracy: 1e-9)
        XCTAssertEqual(l[2], 0.3, accuracy: 1e-9)
        XCTAssertEqual(EmitterSolve.levels(emitters: [[1, 0, 0], [0, 2, 0], [0, 0, 4]], target: [3, 4, 2])!, [3, 2, 0.5])
        XCTAssertNil(EmitterSolve.levels(emitters: [[1, 2, 3], [2, 4, 6], [0, 0, 1]], target: [1, 1, 1]))
        XCTAssertNil(EmitterSolve.levels(emitters: [red, green], target: [1, 1, 1]))
        XCTAssertNil(EmitterSolve.levels(emitters: [red, green, blue], target: [1, 1]))
    }

    func testFit() {
        XCTAssertEqual(EmitterSolve.fit([3, 2, 0.5]), [1, 2.0 / 3.0, 0.5 / 3.0])
        XCTAssertEqual(EmitterSolve.fit([0.2, -1e-12, 0.4]), [0.2, 0, 0.4])
        XCTAssertNil(EmitterSolve.fit([0.2, -0.1, 0.4]))
        XCTAssertEqual(EmitterSolve.fit([]), [])
    }
}
