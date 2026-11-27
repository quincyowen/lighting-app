import XCTest
@testable import LightEngine

final class PixelFrameSinkTests: XCTestCase {
    func testFrame() {
        let f = PadNDIOut.frame(colors: [PadRGB(1, 0, 0)], cols: 1, rows: 1, scale: 2)
        XCTAssertEqual(f.width, 2)
        XCTAssertEqual(f.height, 2)
        XCTAssertEqual(f.rgba, [255, 0, 0, 255, 255, 0, 0, 255, 255, 0, 0, 255, 255, 0, 0, 255])
    }

    func testRecordingKeepsLatest() {
        let sink = RecordingFrameSink(name: "Lighting Pad", keep: 2)
        XCTAssertEqual(sink.name, "Lighting Pad")
        sink.publish(PixelFrame.solid(width: 1, height: 1, r: 1, g: 0, b: 0))
        sink.publish(PixelFrame.solid(width: 1, height: 1, r: 2, g: 0, b: 0))
        sink.publish(PixelFrame.solid(width: 1, height: 1, r: 3, g: 0, b: 0))
        XCTAssertEqual(sink.frames.map { $0.rgba[0] }, [2, 3])
        let one = RecordingFrameSink(name: "x", keep: 0)
        one.publish(PixelFrame.solid(width: 1, height: 1, r: 7, g: 0, b: 0))
        one.publish(PixelFrame.solid(width: 1, height: 1, r: 8, g: 0, b: 0))
        XCTAssertEqual(one.frames.map { $0.rgba[0] }, [8])
    }

    func testPublish() {
        let sink = RecordingFrameSink(name: "s", keep: 5)
        PadNDIOut.publish(colors: [PadRGB(0, 0, 1), PadRGB(0, 1, 0)], cols: 2, rows: 1, scale: 1, to: sink)
        XCTAssertEqual(sink.frames, [PixelFrame(width: 2, height: 1, rgba: [0, 0, 255, 255, 0, 255, 0, 255])])
    }
}
