import XCTest
@testable import LightEngine

final class TimecodeSeekTests: XCTestCase {
    func testClassify() {
        XCTAssertEqual(TimecodeSeek.classify(previous: nil, current: 10, elapsed: 0.04, tolerance: 0.01), "start")
        XCTAssertEqual(TimecodeSeek.classify(previous: 10, current: 10.04, elapsed: 0.04, tolerance: 0.01), "play")
        XCTAssertEqual(TimecodeSeek.classify(previous: 10, current: 10, elapsed: 0.04, tolerance: 0.01), "paused")
        XCTAssertEqual(TimecodeSeek.classify(previous: 10, current: 70, elapsed: 0.04, tolerance: 0.01), "jump")
        XCTAssertEqual(TimecodeSeek.classify(previous: 10, current: 9, elapsed: 0.04, tolerance: 0.01), "jump")
        XCTAssertEqual(TimecodeSeek.classify(previous: 10, current: 10.06, elapsed: 0.04, tolerance: 0.01), "jump")
        XCTAssertEqual(TimecodeSeek.classify(previous: 10, current: 10.06, elapsed: 0.04, tolerance: 0.03), "play")
        XCTAssertEqual(TimecodeSeek.classify(previous: 10, current: 10.5, elapsed: 0, tolerance: 1), "jump")
        XCTAssertEqual(TimecodeSeek.classify(previous: 10, current: 10.04, elapsed: 0.05, tolerance: -1), "jump")
    }
}
