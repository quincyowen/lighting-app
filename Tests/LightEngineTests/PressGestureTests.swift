import XCTest
@testable import LightEngine

final class PressGestureTests: XCTestCase {
    func testSingles() {
        XCTAssertEqual(PressGesture.classify(presses: [(0, 0.1)], longPress: 0.5, doubleGap: 0.3), [.tap])
        XCTAssertEqual(PressGesture.classify(presses: [(0, 0.8)], longPress: 0.5, doubleGap: 0.3), [.longPress])
        XCTAssertEqual(PressGesture.classify(presses: [], longPress: 0.5, doubleGap: 0.3), [])
    }

    func testSequences() {
        XCTAssertEqual(PressGesture.classify(presses: [(0, 0.1), (0.3, 0.35)], longPress: 0.5, doubleGap: 0.3), [.doubleTap])
        XCTAssertEqual(PressGesture.classify(presses: [(0, 0.1), (0.5, 0.6)], longPress: 0.5, doubleGap: 0.3), [.tap, .tap])
        XCTAssertEqual(PressGesture.classify(presses: [(0, 0.1), (0.2, 1.0)], longPress: 0.5, doubleGap: 0.3), [.tap, .longPress])
        XCTAssertEqual(PressGesture.classify(presses: [(0, 0.1), (0.2, 0.25), (0.3, 0.35)], longPress: 0.5, doubleGap: 0.3), [.doubleTap, .tap])
    }
}
