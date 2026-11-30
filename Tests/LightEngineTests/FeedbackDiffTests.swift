import XCTest
@testable import LightEngine

final class FeedbackDiffTests: XCTestCase {
    typealias C = FeedbackDiff.Change

    func testChanges() {
        let prev = ["/page/1/button/1": 1.0, "/page/1/button/2": 0.5, "/master": 0.8, "/gone": 0.3, "/gone0": 0]
        let cur = ["/page/1/button/1": 1.0, "/page/1/button/2": 0.5004, "/master": 0.75, "/new": 0]
        XCTAssertEqual(FeedbackDiff.changes(previous: prev, current: cur),
                       [C(address: "/gone", value: 0), C(address: "/master", value: 0.75), C(address: "/new", value: 0)])
        XCTAssertEqual(FeedbackDiff.changes(previous: prev, current: cur, epsilon: 0.0001).map { $0.address },
                       ["/gone", "/master", "/new", "/page/1/button/2"])
        XCTAssertEqual(FeedbackDiff.changes(previous: [:], current: [:]), [])
    }
}
