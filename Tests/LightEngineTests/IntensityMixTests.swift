import XCTest
@testable import LightEngine

final class IntensityMixTests: XCTestCase {
    func e(_ id: String, _ p: PlaybackPriority, _ level: Double, _ serial: Int) -> IntensityEntry {
        IntensityEntry(id: id, priority: p, level: level, serial: serial)
    }

    func testOrder() {
        XCTAssertTrue(PlaybackPriority.swap > .htp)
        XCTAssertTrue(PlaybackPriority.htp > .highest)
        XCTAssertTrue(PlaybackPriority.lowest < .low)
        XCTAssertTrue(PlaybackPriority.superPriority > .swap)
    }

    func testEmpty() {
        XCTAssertEqual(IntensityMix.resolve([]), 0)
        XCTAssertEqual(IntensityMix.winners([]), [])
    }

    func testLatestWinsInLTP() {
        let list = [e("a", .ltp, 0.8, 1), e("b", .ltp, 0.3, 2)]
        XCTAssertEqual(IntensityMix.resolve(list), 0.3)
        XCTAssertEqual(IntensityMix.winners(list), ["b"])
    }

    func testHTPBeatsHighestAndTakesMax() {
        let list = [e("a", .htp, 0.8, 1), e("b", .htp, 0.3, 2), e("c", .highest, 1, 3)]
        XCTAssertEqual(IntensityMix.resolve(list), 0.8)
        XCTAssertEqual(IntensityMix.winners(list), ["a"])
        let tie = [e("b", .htp, 0.5, 2), e("a", .htp, 0.5, 1)]
        XCTAssertEqual(IntensityMix.winners(tie), ["a", "b"])
    }

    func testSuperAndClamp() {
        let list = [e("a", .superPriority, 0.1, 1), e("b", .swap, 1, 5)]
        XCTAssertEqual(IntensityMix.resolve(list), 0.1)
        XCTAssertEqual(IntensityMix.winners(list), ["a"])
        XCTAssertEqual(IntensityMix.resolve([e("x", .low, 1.5, 1)]), 1)
    }
}
