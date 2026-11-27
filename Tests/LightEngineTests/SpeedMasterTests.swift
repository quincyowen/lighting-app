import XCTest
@testable import LightEngine

final class SpeedMasterTests: XCTestCase {
    func testRate() {
        XCTAssertEqual(SpeedMaster.rate(bpm: 120, baseBPM: 60), 2)
        XCTAssertEqual(SpeedMaster.rate(bpm: 90, baseBPM: 120), 0.75)
        XCTAssertEqual(SpeedMaster.rate(bpm: 100, baseBPM: 0), 1)
        XCTAssertEqual(SpeedMaster.rate(bpm: -5, baseBPM: 120), 0)
    }

    func testCombined() {
        XCTAssertEqual(SpeedMaster.combined([2, 0.5, 1.5]), 1.5)
        XCTAssertEqual(SpeedMaster.combined([]), 1)
        XCTAssertEqual(SpeedMaster.combined([2, -1]), 0)
    }

    func testDurationAndDoubleHalf() {
        XCTAssertEqual(SpeedMaster.scaledDuration(4, rate: 2), 2)
        XCTAssertEqual(SpeedMaster.scaledDuration(3, rate: 0.75), 4)
        XCTAssertEqual(SpeedMaster.scaledDuration(1, rate: 0), Double.infinity)
        XCTAssertEqual(SpeedMaster.halved(128), 64)
        XCTAssertEqual(SpeedMaster.doubled(60), 120)
        XCTAssertEqual(SpeedMaster.doubled(600), 999)
    }
}
