import XCTest
@testable import LightEngine

final class PositionPadTests: XCTestCase {
    private func same(_ a: [Double], _ b: [Double], file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(a.count, b.count, file: file, line: line)
        for (x, y) in zip(a, b) { XCTAssertEqual(x, y, accuracy: 1e-9, file: file, line: line) }
    }

    func testDefaultAndInverted() {
        same(PositionPad.panTilt(x: 0.25, y: 0, invertX: false, invertY: false, swap: false), [0.25, 1])
        same(PositionPad.panTilt(x: 0.25, y: 0.75, invertX: true, invertY: true, swap: false), [0.75, 0.75])
        same(PositionPad.panTilt(x: -1, y: 2, invertX: false, invertY: false, swap: false), [0, 0])
    }

    func testSwap() {
        same(PositionPad.panTilt(x: 0.2, y: 0.6, invertX: false, invertY: false, swap: true), [0.4, 0.2])
        same(PositionPad.point(pan: 0.4, tilt: 0.2, invertX: false, invertY: false, swap: true), [0.2, 0.6])
    }

    func testRoundTrip() {
        for flags in [(false, false, false), (true, false, true), (false, true, false), (true, true, true)] {
            let pt = PositionPad.panTilt(x: 0.3, y: 0.8, invertX: flags.0, invertY: flags.1, swap: flags.2)
            same(PositionPad.point(pan: pt[0], tilt: pt[1], invertX: flags.0, invertY: flags.1, swap: flags.2), [0.3, 0.8])
        }
    }
}
