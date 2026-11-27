import XCTest
@testable import LightEngine

final class PixelFrameSourceTests: XCTestCase {
    func testSolid() {
        XCTAssertEqual(PixelFrame.solid(width: 2, height: 1, r: 10, g: 20, b: 30).rgba, [10, 20, 30, 255, 10, 20, 30, 255])
    }

    func testMissingOrBadFrame() {
        let none = StaticFrameSource(name: "Wirecast", frame: nil)
        XCTAssertEqual(none.name, "Wirecast")
        XCTAssertNil(NDIPixelMap.cells(from: none, cols: 2, rows: 1))
        XCTAssertNil(NDIPixelMap.intensities(from: none, cols: 2, rows: 1))
        let bad = StaticFrameSource(name: "bad", frame: PixelFrame(width: 2, height: 2, rgba: [0, 0, 0, 255]))
        XCTAssertNil(NDIPixelMap.cells(from: bad, cols: 2, rows: 1))
    }

    func testSampling() {
        let solid = StaticFrameSource(name: "s", frame: PixelFrame.solid(width: 4, height: 2, r: 255, g: 0, b: 255))
        XCTAssertEqual(NDIPixelMap.cells(from: solid, cols: 2, rows: 1), [[1, 0, 1], [1, 0, 1]])
        XCTAssertEqual(NDIPixelMap.intensities(from: solid, cols: 2, rows: 1), [1, 1])
        let split = StaticFrameSource(name: "split", frame: PixelFrame(width: 2, height: 1, rgba: [255, 0, 0, 255, 0, 0, 0, 255]))
        XCTAssertEqual(NDIPixelMap.cells(from: split, cols: 2, rows: 1), [[1, 0, 0], [0, 0, 0]])
        XCTAssertEqual(NDIPixelMap.intensities(from: split, cols: 2, rows: 1), [1, 0])
    }

    func testSourceUpdates() {
        let src = StaticFrameSource(name: "s", frame: nil)
        XCTAssertNil(NDIPixelMap.intensities(from: src, cols: 1, rows: 1))
        src.frame = PixelFrame.solid(width: 1, height: 1, r: 0, g: 255, b: 0)
        XCTAssertEqual(NDIPixelMap.intensities(from: src, cols: 1, rows: 1), [1])
    }
}
