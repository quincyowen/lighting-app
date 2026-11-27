import XCTest
@testable import LightEngine

final class PadHitsTests: XCTestCase {
    func testSingleHit() {
        var h = PadHits(cols: 5, rows: 1, speed: 1, width: 1)
        h.fire(originCol: 2, originRow: 0, at: 10)
        XCTAssertEqual(h.levels(at: 10), [0, 0, 1, 0, 0])
        XCTAssertEqual(h.levels(at: 11), [0, 1, 0, 1, 0])
        XCTAssertEqual(h.levels(at: 9), [0, 0, 0, 0, 0])
    }

    func testTwoHitsTakeMaximum() {
        var h = PadHits(cols: 5, rows: 1, speed: 1, width: 1)
        h.fire(originCol: 0, originRow: 0, at: 0)
        h.fire(originCol: 4, originRow: 0, at: 1)
        XCTAssertEqual(h.active.count, 2)
        XCTAssertEqual(h.levels(at: 1), [0, 1, 0, 0, 1])
    }

    func testMatches2DChase() {
        var h = PadHits(cols: 3, rows: 3, speed: 2, width: 1.5)
        h.fire(originCol: 1, originRow: 1, at: 0)
        XCTAssertEqual(h.levels(at: 0.25), SwipeChase.levels2D(cols: 3, rows: 3, originCol: 1, originRow: 1, speed: 2, width: 1.5, t: 0.25))
    }

    func testPrune() {
        var h = PadHits(cols: 5, rows: 1, speed: 1, width: 1)
        h.fire(originCol: 2, originRow: 0, at: 0)
        h.fire(originCol: 2, originRow: 0, at: 10)
        h.prune(at: 3)
        XCTAssertEqual(h.active.count, 2)
        h.prune(at: 3.5)
        XCTAssertEqual(h.active, [PadHit(originCol: 2, originRow: 0, startTime: 10)])
    }
}
