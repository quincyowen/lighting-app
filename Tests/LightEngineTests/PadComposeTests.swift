import XCTest
@testable import LightEngine

final class PadComposeTests: XCTestCase {
    func testLevelsTakeMaximum() {
        var state = PadState(cols: 5, rows: 1, halfLife: 1)
        state.paint([0, 0.3, 0, 0, 0.9])
        var hits = PadHits(cols: 5, rows: 1, speed: 1, width: 1)
        hits.fire(originCol: 2, originRow: 0, at: 0)
        XCTAssertEqual(PadCompose.levels(state: state, hits: hits, at: 0), [0, 0.3, 1, 0, 0.9])
    }

    func testQuickSwipeFiresHit() {
        var hits = PadHits(cols: 5, rows: 1, speed: 1, width: 1)
        XCTAssertTrue(PadCompose.handleRelease(startX: 0.1, startY: 0.5, endX: 0.6, endY: 0.5, duration: 0.1, at: 3, hits: &hits))
        XCTAssertEqual(hits.active, [PadHit(originCol: 0, originRow: 0, startTime: 3)])
    }

    func testSlowDragAndTapDoNothing() {
        var hits = PadHits(cols: 5, rows: 1, speed: 1, width: 1)
        XCTAssertFalse(PadCompose.handleRelease(startX: 0.1, startY: 0.5, endX: 0.6, endY: 0.5, duration: 1, at: 3, hits: &hits))
        XCTAssertFalse(PadCompose.handleRelease(startX: 0.5, startY: 0.5, endX: 0.5, endY: 0.5, duration: 0.1, at: 3, hits: &hits))
        XCTAssertEqual(hits.active, [])
    }
}
