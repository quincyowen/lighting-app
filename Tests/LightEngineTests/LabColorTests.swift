import XCTest
@testable import LightEngine

final class LabColorTests: XCTestCase {
    func testLab() {
        let w = LabColor.lab([1, 1, 1])
        XCTAssertEqual(w[0], 100, accuracy: 0.01)
        XCTAssertEqual(w[1], 0, accuracy: 0.05)
        XCTAssertEqual(w[2], 0, accuracy: 0.05)
        let r = LabColor.lab([1, 0, 0])
        XCTAssertEqual(r[0], 53.24, accuracy: 0.05)
        XCTAssertEqual(r[1], 80.09, accuracy: 0.1)
        XCTAssertEqual(r[2], 67.20, accuracy: 0.1)
        let gray = LabColor.lab([0.5, 0.5, 0.5])
        XCTAssertEqual(gray[0], 53.39, accuracy: 0.05)
        XCTAssertEqual(LabColor.lab([0, 0, 0]), [0, 0, 0])
        XCTAssertEqual(LabColor.lab([2, -1, 0]), LabColor.lab([1, 0, 0]))
        XCTAssertEqual(LabColor.lab([1, 1]), [0, 0, 0])
        let dark = LabColor.lab([0.01, 0.01, 0.01])
        XCTAssertEqual(dark[0], 0.7006, accuracy: 0.01)
    }

    func testDeltaE() {
        XCTAssertEqual(LabColor.deltaE([1, 1, 1], [0, 0, 0]), 100, accuracy: 0.05)
        XCTAssertEqual(LabColor.deltaE([0.2, 0.4, 0.6], [0.2, 0.4, 0.6]), 0)
        XCTAssertGreaterThan(LabColor.deltaE([0, 0, 1], [0, 0, 0.9]), 1)
    }
}
