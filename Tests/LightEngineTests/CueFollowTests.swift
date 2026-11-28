import XCTest
@testable import LightEngine

final class CueFollowTests: XCTestCase {
    func testAutoGoAt() {
        XCTAssertNil(CueFollow.autoGoAt(cueStart: 10, delay: 1, fade: 2, wait: nil, afterCompletion: true))
        XCTAssertEqual(CueFollow.autoGoAt(cueStart: 10, delay: 1, fade: 2, wait: 0.5, afterCompletion: true), 13.5)
        XCTAssertEqual(CueFollow.autoGoAt(cueStart: 10, delay: 1, fade: 2, wait: 0.5, afterCompletion: false), 10.5)
        XCTAssertEqual(CueFollow.autoGoAt(cueStart: 10, delay: -1, fade: 2, wait: -3, afterCompletion: true), 12)
    }

    func testChain() {
        XCTAssertEqual(CueFollow.chain(start: 0, cues: [[0, 2, 1], [1, 3, 0], [0, 1, -1], [0, 0, 0]]), [0, 3, 7])
        XCTAssertEqual(CueFollow.chain(start: 5, cues: []), [])
        XCTAssertEqual(CueFollow.chain(start: 5, cues: [[0, 1, -1]]), [5])
    }
}
