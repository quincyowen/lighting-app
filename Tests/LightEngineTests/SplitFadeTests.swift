import XCTest
@testable import LightEngine

final class SplitFadeTests: XCTestCase {
    let t = SplitFade.Timing(inFade: 2, outFade: 4, inDelay: 0, outDelay: 1)

    func testRisingAndFalling() {
        XCTAssertEqual(SplitFade.value(from: 0, to: 1, elapsed: 1, timing: t), 0.5, accuracy: 1e-12)
        XCTAssertEqual(SplitFade.value(from: 0, to: 1, elapsed: 3, timing: t), 1, accuracy: 1e-12)
        XCTAssertEqual(SplitFade.value(from: 1, to: 0, elapsed: 0.5, timing: t), 1, accuracy: 1e-12)
        XCTAssertEqual(SplitFade.value(from: 1, to: 0, elapsed: 3, timing: t), 0.5, accuracy: 1e-12)
        XCTAssertEqual(SplitFade.value(from: 1, to: 0, elapsed: 10, timing: t), 0, accuracy: 1e-12)
        XCTAssertEqual(SplitFade.value(from: 0.4, to: 0.4, elapsed: 0, timing: t), 0.4, accuracy: 1e-12)
        XCTAssertEqual(SplitFade.value(from: 0, to: 1, elapsed: 0, timing: .init()), 1, accuracy: 1e-12)
    }

    func testDuration() {
        XCTAssertEqual(SplitFade.duration(from: 0, to: 1, timing: t), 2, accuracy: 1e-12)
        XCTAssertEqual(SplitFade.duration(from: 1, to: 0, timing: t), 5, accuracy: 1e-12)
        XCTAssertEqual(SplitFade.duration(from: 1, to: 1, timing: t), 0, accuracy: 1e-12)
    }
}
