import XCTest
@testable import LightEngine

final class TouchTargetTests: XCTestCase {
    func testExpanded() {
        XCTAssertEqual(TouchTarget.expanded(x: 100, y: 100, width: 24, height: 60), [90, 100, 44, 60])
        XCTAssertEqual(TouchTarget.expanded(x: 0, y: 0, width: 80, height: 80), [0, 0, 80, 80])
        XCTAssertEqual(TouchTarget.expanded(x: 10, y: 10, width: 0, height: 0, minSize: 20), [0, 0, 20, 20])
    }

    func testHit() {
        let targets: [[Double]] = [[0, 0, 100, 100], [50, 50, 20, 20], [1, 2, 3]]
        XCTAssertEqual(TouchTarget.hit(x: 60, y: 60, targets: targets), 1)
        XCTAssertEqual(TouchTarget.hit(x: 10, y: 10, targets: targets), 0)
        XCTAssertEqual(TouchTarget.hit(x: 100, y: 100, targets: targets), 0)
        XCTAssertNil(TouchTarget.hit(x: 101, y: 50, targets: targets))
        XCTAssertNil(TouchTarget.hit(x: 2, y: 3, targets: [[1, 2, 3]]))
    }
}
