import XCTest
@testable import LightEngine

final class PadSymmetryTests: XCTestCase {
    func testMirrors() {
        XCTAssertEqual(PadSymmetry.points(x: 0.2, y: 0.3, mode: .none), [[0.2, 0.3]])
        XCTAssertEqual(PadSymmetry.points(x: 0.25, y: 0.5, mode: .mirrorX), [[0.25, 0.5], [0.75, 0.5]])
        XCTAssertEqual(PadSymmetry.points(x: 0.25, y: 0.75, mode: .mirrorY), [[0.25, 0.75], [0.25, 0.25]])
        XCTAssertEqual(PadSymmetry.points(x: 0.25, y: 0.75, mode: .quad), [[0.25, 0.75], [0.75, 0.75], [0.25, 0.25], [0.75, 0.25]])
    }

    func testRadial() {
        let six = PadSymmetry.points(x: 1, y: 0.5, mode: .radial6)
        XCTAssertEqual(six.count, 6)
        XCTAssertEqual(six[0][0], 1, accuracy: 1e-12)
        XCTAssertEqual(six[3][0], 0, accuracy: 1e-12)
        XCTAssertEqual(six[3][1], 0.5, accuracy: 1e-12)
        XCTAssertEqual(six[1][0], 0.75, accuracy: 1e-12)
        XCTAssertEqual(six[1][1], 0.5 + 0.5 * sin(Double.pi / 3), accuracy: 1e-12)
        let three = PadSymmetry.points(x: 0.5, y: 0.5, mode: .radial3)
        XCTAssertEqual(three.count, 3)
        XCTAssertEqual(three[2][1], 0.5, accuracy: 1e-12)
    }
}
