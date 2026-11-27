import XCTest
@testable import LightEngine

final class SwipeGestureTests: XCTestCase {
    func testClassify() {
        XCTAssertEqual(SwipeGesture.classify(startX: 0.2, startY: 0.5, endX: 0.6, endY: 0.55, duration: 0.1), .right)
        XCTAssertEqual(SwipeGesture.classify(startX: 0.6, startY: 0.5, endX: 0.2, endY: 0.45, duration: 0.1), .left)
        XCTAssertEqual(SwipeGesture.classify(startX: 0.5, startY: 0.8, endX: 0.5, endY: 0.3, duration: 0.2), .up)
        XCTAssertEqual(SwipeGesture.classify(startX: 0.5, startY: 0.3, endX: 0.52, endY: 0.8, duration: 0.2), .down)
        XCTAssertEqual(SwipeGesture.classify(startX: 0.2, startY: 0.5, endX: 0.6, endY: 0.5, duration: 0.4), .none)
        XCTAssertEqual(SwipeGesture.classify(startX: 0.2, startY: 0.5, endX: 0.3, endY: 0.5, duration: 0.1), .none)
        XCTAssertEqual(SwipeGesture.classify(startX: 0.2, startY: 0.5, endX: 0.6, endY: 0.5, duration: 0), .none)
        XCTAssertEqual(SwipeGesture.classify(startX: 0.2, startY: 0.5, endX: 0.6, endY: 0.5, duration: 0.4, minDistance: 0.1, maxDuration: 0.5), .right)
    }

    func testTap() {
        XCTAssertTrue(SwipeGesture.isTap(startX: 0.5, startY: 0.5, endX: 0.51, endY: 0.5, duration: 0.1))
        XCTAssertFalse(SwipeGesture.isTap(startX: 0.5, startY: 0.5, endX: 0.6, endY: 0.5, duration: 0.1))
        XCTAssertFalse(SwipeGesture.isTap(startX: 0.5, startY: 0.5, endX: 0.5, endY: 0.5, duration: 0.5))
    }
}