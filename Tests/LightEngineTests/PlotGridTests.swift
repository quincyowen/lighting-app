import XCTest
@testable import LightEngine

final class PlotGridTests: XCTestCase {
    func testSnap() {
        XCTAssertEqual(PlotGrid.snap(1.13, spacing: 0.25), 1.25, accuracy: 1e-9)
        XCTAssertEqual(PlotGrid.snap(-0.13, spacing: 0.25), -0.25, accuracy: 1e-9)
        XCTAssertEqual(PlotGrid.snap(0.12, spacing: 0.25), 0, accuracy: 1e-9)
        XCTAssertEqual(PlotGrid.snap(0.12, spacing: 0), 0.12)
    }

    func testLines() {
        XCTAssertEqual(PlotGrid.lines(from: -0.6, to: 1.1, spacing: 0.5), [-0.5, 0, 0.5, 1.0])
        XCTAssertEqual(PlotGrid.lines(from: 2, to: 0, spacing: 1), [0, 1, 2])
        XCTAssertEqual(PlotGrid.lines(from: 0.1, to: 0.2, spacing: 1), [])
        XCTAssertEqual(PlotGrid.lines(from: 0, to: 1e9, spacing: 1).count, 10_000)
        XCTAssertEqual(PlotGrid.lines(from: 0, to: 1, spacing: -1), [])
    }

    func testMajor() {
        XCTAssertTrue(PlotGrid.isMajor(2.0, spacing: 0.5, every: 4))
        XCTAssertFalse(PlotGrid.isMajor(1.5, spacing: 0.5, every: 4))
        XCTAssertTrue(PlotGrid.isMajor(-2.0, spacing: 0.5, every: 4))
        XCTAssertFalse(PlotGrid.isMajor(2.0, spacing: 0.5, every: 0))
    }
}
