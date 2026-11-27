import XCTest
@testable import LightEngine

final class FadeRemainingTests: XCTestCase {
    func testSecondsAndProgress() {
        XCTAssertEqual(FadeRemaining.seconds(elapsed: 1, delay: 0.5, fade: 2), 1.5)
        XCTAssertEqual(FadeRemaining.seconds(elapsed: 5, delay: 0, fade: 2), 0)
        XCTAssertEqual(FadeRemaining.progress(elapsed: 0.25, delay: 0.5, fade: 2), 0)
        XCTAssertEqual(FadeRemaining.progress(elapsed: 1.5, delay: 0.5, fade: 2), 0.5)
        XCTAssertEqual(FadeRemaining.progress(elapsed: 9, delay: 0.5, fade: 2), 1)
        XCTAssertEqual(FadeRemaining.progress(elapsed: 1, delay: 1, fade: 0), 1)
    }

    func testLabel() {
        XCTAssertEqual(FadeRemaining.label(elapsed: 1, delay: 0.5, fade: 2), "1.5s")
        XCTAssertEqual(FadeRemaining.label(elapsed: 3, delay: 0, fade: 2), "")
    }
}
