import XCTest
@testable import LightEngine

final class PinchZoomTests: XCTestCase {
    func testZoom() {
        XCTAssertEqual(PinchZoom.zoom(scale: 1, offset: [0, 0], anchor: [100, 50], factor: 2, minScale: 0.1, maxScale: 10), [2, -100, -50])
        XCTAssertEqual(PinchZoom.zoom(scale: 2, offset: [-100, -50], anchor: [100, 50], factor: 0.5, minScale: 0.1, maxScale: 10), [1, 0, 0])
        XCTAssertEqual(PinchZoom.zoom(scale: 4, offset: [10, 20], anchor: [10, 20], factor: 3, minScale: 0.1, maxScale: 8), [8, 10, 20])
        XCTAssertEqual(PinchZoom.zoom(scale: 1, offset: [0, 0], anchor: [100, 100], factor: 0.01, minScale: 4, maxScale: 0.5), [0.5, 50, 50])
    }

    func testInvalid() {
        XCTAssertEqual(PinchZoom.zoom(scale: 1, offset: [5, 6], anchor: [0, 0], factor: 0, minScale: 0.1, maxScale: 10), [1, 5, 6])
        XCTAssertEqual(PinchZoom.zoom(scale: 0, offset: [5, 6], anchor: [0, 0], factor: 2, minScale: 0.1, maxScale: 10), [0, 5, 6])
        XCTAssertEqual(PinchZoom.zoom(scale: 1, offset: [5], anchor: [0, 0], factor: 2, minScale: 0.1, maxScale: 10), [1, 0, 0])
    }
}
