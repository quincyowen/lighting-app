import XCTest
@testable import LightEngine

final class OnsetDetectorTests: XCTestCase {
    func testDetects() {
        var d = OnsetDetector(history: 4, sensitivity: 1.5, minInterval: 0.1, floor: 0.01)
        let input: [Double] = [0.1, 0.1, 0.1, 0.1, 0.5, 0.6, 0.1, 0.1, 0.1, 0.1, 0.9]
        let got = input.enumerated().map { d.feed(energy: $1, time: Double($0) * 0.05) }
        XCTAssertEqual(got, [false, false, false, false, true, false, false, false, false, false, true])
    }

    func testFloorAndRefractory() {
        var quiet = OnsetDetector(history: 2, sensitivity: 1.5, minInterval: 0, floor: 0.01)
        XCTAssertFalse(quiet.feed(energy: 0.001, time: 0))
        XCTAssertFalse(quiet.feed(energy: 0.001, time: 0.1))
        XCTAssertFalse(quiet.feed(energy: 0.009, time: 0.2))
        var r = OnsetDetector(history: 1, sensitivity: 1.2, minInterval: 0.3, floor: 0)
        XCTAssertFalse(r.feed(energy: 1, time: 0))
        XCTAssertTrue(r.feed(energy: 2, time: 0.1))
        XCTAssertFalse(r.feed(energy: 3, time: 0.2))
        XCTAssertTrue(r.feed(energy: 4, time: 0.4))
    }
}
