import XCTest
@testable import LightEngine

final class PlotMirrorTests: XCTestCase {
    func testMirrorAroundSelectionCentre() {
        XCTAssertEqual(PlotMirror.mirrored([[1, 0], [3, 2]], axis: "x", about: nil), [[3, 0], [1, 2]])
        XCTAssertEqual(PlotMirror.mirrored([[1, 0], [3, 2]], axis: "y", about: nil), [[1, 2], [3, 0]])
    }

    func testMirrorAroundGivenLineAndOddInput() {
        XCTAssertEqual(PlotMirror.mirrored([[1, 0, 5], [3, 2], [7]], axis: "x", about: 0), [[-1, 0, 5], [-3, 2], [7]])
        XCTAssertEqual(PlotMirror.mirrored([[1, 0]], axis: "z", about: 0), [[1, 0]])
        XCTAssertEqual(PlotMirror.mirrored([[7]], axis: "x", about: nil), [[7]])
    }

    func testRotation() {
        XCTAssertEqual(PlotMirror.rotation(30, axis: "x"), 150)
        XCTAssertEqual(PlotMirror.rotation(30, axis: "y"), 330)
        XCTAssertEqual(PlotMirror.rotation(0, axis: "x"), 180)
        XCTAssertEqual(PlotMirror.rotation(270, axis: "x"), 270)
        XCTAssertEqual(PlotMirror.rotation(-90, axis: "q"), 270)
    }
}
