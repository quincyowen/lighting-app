import XCTest
@testable import LightEngine

final class ZoomToCursorTests: XCTestCase {
    func check(_ r: ZoomResult, _ t: [Double], _ radius: Double, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(r.radius, radius, accuracy: 1e-9, file: file, line: line)
        XCTAssertEqual(r.target.count, t.count, file: file, line: line)
        for i in 0..<min(t.count, r.target.count) { XCTAssertEqual(r.target[i], t[i], accuracy: 1e-9, file: file, line: line) }
    }

    func testZoomTowardCursor() {
        check(ZoomToCursor.zoom(target: [0, 0, 0], radius: 10, cursor: [4, 0, 0], factor: 0.5, minRadius: 1, maxRadius: 100), [2, 0, 0], 5)
        check(ZoomToCursor.zoom(target: [0, 0, 0], radius: 10, cursor: [4, 0, 0], factor: 2, minRadius: 1, maxRadius: 100), [-4, 0, 0], 20)
        check(ZoomToCursor.zoom(target: [1, 1, 1], radius: 10, cursor: [1, 1, 1], factor: 0.5, minRadius: 1, maxRadius: 100), [1, 1, 1], 5)
    }

    func testLimitsAndBadInput() {
        check(ZoomToCursor.zoom(target: [0, 0, 0], radius: 10, cursor: [4, 0, 0], factor: 0.5, minRadius: 8, maxRadius: 100), [0.8, 0, 0], 8)
        check(ZoomToCursor.zoom(target: [0, 0, 0], radius: 10, cursor: [4, 0, 0], factor: 20, minRadius: 1, maxRadius: 10), [0, 0, 0], 10)
        check(ZoomToCursor.zoom(target: [0, 0], radius: 10, cursor: [4, 0, 0], factor: 0.5, minRadius: 1, maxRadius: 100), [0, 0], 5)
        check(ZoomToCursor.zoom(target: [0, 0, 0], radius: 0, cursor: [4, 0, 0], factor: 0.5, minRadius: 1, maxRadius: 100), [0, 0, 0], 1)
    }
}
