import XCTest
@testable import LightEngine

final class FrameRatePacerTests: XCTestCase {
    func testHalvesSixtyToThirty() {
        var p = FrameRatePacer(fps: 30)
        let got = (0..<12).map { p.accept(time: Double($0) / 60) }
        XCTAssertEqual(got, [true, false, true, false, true, false, true, false, true, false, true, false])
    }

    func testJitterBehindAndReset() {
        var p = FrameRatePacer(fps: 10)
        XCTAssertTrue(p.accept(time: 1.0))
        XCTAssertFalse(p.accept(time: 1.05))
        XCTAssertTrue(p.accept(time: 1.0996))
        XCTAssertTrue(p.accept(time: 2.0))
        XCTAssertFalse(p.accept(time: 2.05))
        XCTAssertTrue(p.accept(time: 2.1))
        XCTAssertTrue(p.accept(time: 0.5))
        XCTAssertFalse(p.accept(time: 0.55))
        var all = FrameRatePacer(fps: 0)
        XCTAssertTrue(all.accept(time: 1))
        XCTAssertTrue(all.accept(time: 1))
    }
}
