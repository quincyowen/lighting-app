import XCTest
@testable import LightEngine

final class TrackingOpsTests: XCTestCase {
    private let cues: [[String: Double]] = [["Dim": 1, "Red": 1], ["Red": 0.5], ["Dim": 0.3], ["Dim": 0.3, "Red": 0.5, "Blue": 1]]

    func testState() {
        XCTAssertEqual(TrackingOps.state(cues, at: 2), ["Dim": 0.3, "Red": 0.5])
        XCTAssertEqual(TrackingOps.state(cues, at: 0), ["Dim": 1, "Red": 1])
        XCTAssertEqual(TrackingOps.state(cues, at: 9), [:])
    }

    func testBlock() {
        let b = TrackingOps.blocked(cues, at: 1)
        XCTAssertEqual(b[1], ["Dim": 1, "Red": 0.5])
        XCTAssertEqual(b[0], cues[0])
        XCTAssertEqual(TrackingOps.blocked(cues, at: -1), cues)
    }

    func testUnblock() {
        XCTAssertEqual(TrackingOps.unblocked(cues, at: 3)[3], ["Blue": 1])
        XCTAssertEqual(TrackingOps.unblocked(cues, at: 0), cues)
        let roundTrip = TrackingOps.unblocked(TrackingOps.blocked(cues, at: 2), at: 2)
        XCTAssertEqual(roundTrip[2], ["Dim": 0.3])
    }
}
