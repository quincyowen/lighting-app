import XCTest
@testable import LightEngine

final class ZoomStepsTests: XCTestCase {
    func testStepping() {
        XCTAssertEqual(ZoomSteps.zoomIn(1), 1.5)
        XCTAssertEqual(ZoomSteps.zoomIn(1.2), 1.5)
        XCTAssertEqual(ZoomSteps.zoomIn(4), 4)
        XCTAssertEqual(ZoomSteps.zoomOut(1), 0.75)
        XCTAssertEqual(ZoomSteps.zoomOut(1.2), 1)
        XCTAssertEqual(ZoomSteps.zoomOut(0.25), 0.25)
    }

    func testFit() {
        XCTAssertEqual(ZoomSteps.fit(contentWidth: 1000, contentHeight: 500, viewWidth: 800, viewHeight: 800), 0.75)
        XCTAssertEqual(ZoomSteps.fit(contentWidth: 100, contentHeight: 100, viewWidth: 300, viewHeight: 300), 3)
        XCTAssertEqual(ZoomSteps.fit(contentWidth: 100, contentHeight: 100, viewWidth: 10, viewHeight: 10), 0.25)
        XCTAssertEqual(ZoomSteps.fit(contentWidth: 0, contentHeight: 100, viewWidth: 10, viewHeight: 10), 1)
    }

    func testLabel() {
        XCTAssertEqual(ZoomSteps.label(0.75), "75%")
        XCTAssertEqual(ZoomSteps.label(1.5), "150%")
        XCTAssertEqual(ZoomSteps.label(0.333), "33%")
    }
}
