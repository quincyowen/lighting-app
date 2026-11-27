import XCTest
@testable import LightEngine

final class NDIPadColorsTests: XCTestCase {
    func testColors() {
        let src = StaticFrameSource(name: "s", frame: PixelFrame.solid(width: 2, height: 1, r: 255, g: 0, b: 255))
        XCTAssertEqual(NDIPixelMap.padColors(from: src, cols: 2, rows: 1), [PadRGB(1, 0, 1), PadRGB(1, 0, 1)])
        let none = StaticFrameSource(name: "n", frame: nil)
        XCTAssertNil(NDIPixelMap.padColors(from: none, cols: 2, rows: 1))
        XCTAssertNil(NDIPixelMap.padState(from: none, cols: 2, rows: 1, halfLife: 1))
    }

    func testState() {
        let src = StaticFrameSource(name: "split", frame: PixelFrame(width: 2, height: 1, rgba: [255, 0, 0, 255, 0, 0, 0, 255]))
        let s = NDIPixelMap.padState(from: src, cols: 2, rows: 1, halfLife: 0.5)
        XCTAssertEqual(s?.levels, [1, 0])
        XCTAssertEqual(s?.halfLife, 0.5)
    }
}
