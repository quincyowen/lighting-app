import XCTest
@testable import LightEngine

final class PlotViewportTests: XCTestCase {
    func testFitAndConvert() {
        let v = PlotViewport.fit(minX: 0, minY: 0, maxX: 100, maxY: 50, viewWidth: 240, viewHeight: 140)
        XCTAssertEqual(v, PlotViewport(scale: 2, offsetX: 20, offsetY: 20))
        let s = v.toScreen(x: 100, y: 50)
        XCTAssertEqual(s.x, 220, accuracy: 1e-9); XCTAssertEqual(s.y, 120, accuracy: 1e-9)
        let w = v.toWorld(x: 120, y: 70)
        XCTAssertEqual(w.x, 50, accuracy: 1e-9); XCTAssertEqual(w.y, 25, accuracy: 1e-9)
        XCTAssertEqual(PlotViewport.fit(minX: 10, minY: 10, maxX: 10, maxY: 10, viewWidth: 200, viewHeight: 100), PlotViewport(scale: 1, offsetX: 90, offsetY: 40))
        XCTAssertEqual(PlotViewport.fit(minX: 0, minY: 0, maxX: 10, maxY: 100, viewWidth: 240, viewHeight: 140).scale, 1, accuracy: 1e-12)
    }

    func testZoom() {
        let v = PlotViewport(scale: 2, offsetX: 20, offsetY: 20)
        XCTAssertEqual(v.zoomed(by: 2, aboutX: 120, y: 70), PlotViewport(scale: 4, offsetX: -80, offsetY: -30))
        XCTAssertEqual(v.zoomed(by: 100, aboutX: 0, y: 0).scale, 50, accuracy: 1e-12)
        XCTAssertEqual(v.zoomed(by: 0, aboutX: 0, y: 0).scale, 0.05, accuracy: 1e-12)
    }
}
