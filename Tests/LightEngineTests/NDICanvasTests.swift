import XCTest
@testable import LightEngine

final class NDICanvasTests: XCTestCase {
    func testMissingFrameIsANoOp() {
        let source = StaticFrameSource(name: "empty", frame: nil)
        var pad = EffectPad(width: 2, height: 1)
        pad.beginStroke(x: 0.25, y: 0.5)
        let before = pad.displayColors()
        NDICanvas.apply(source, to: &pad)
        XCTAssertEqual(pad.displayColors(), before)
    }

    func testPictureReplacesTheCanvasAndPublishes() {
        var rgba = [UInt8](repeating: 0, count: 8)
        rgba[0] = 255
        rgba[3] = 255
        let source = StaticFrameSource(name: "split", frame: PixelFrame(width: 2, height: 1, rgba: rgba))
        var pad = EffectPad(width: 2, height: 1, palette: [PadRGB(0, 1, 0)])
        pad.beginStroke(x: 0.75, y: 0.5)
        NDICanvas.apply(source, to: &pad, gain: 1)
        XCTAssertEqual(pad.sample(x: 0.25, y: 0.5).level, 1, accuracy: 0.001)
        XCTAssertEqual(pad.sample(x: 0.25, y: 0.5).color.r, 1, accuracy: 0.001)
        XCTAssertEqual(pad.sample(x: 0.75, y: 0.5).level, 0, accuracy: 0.001)

        let loop = NDILoopback(name: "Lighting Pad")
        XCTAssertEqual(loop.name, "Lighting Pad")
        XCTAssertNil(loop.latestFrame())
        NDICanvas.publish(pad, to: loop)
        let frame = loop.latestFrame()
        XCTAssertEqual(frame?.width, 2)
        XCTAssertEqual(frame?.height, 1)
        XCTAssertEqual(frame?.rgba.prefix(4).map { Int($0) }, [255, 0, 0, 255])
    }

    func testShortFrameIsIgnored() {
        var pad = EffectPad(width: 2, height: 2)
        pad.ingest(PixelFrame(width: 2, height: 2, rgba: [1, 2, 3]))
        XCTAssertEqual(pad.sample(x: 0.25, y: 0.25).level, 0, accuracy: 0.001)
    }
}
