import XCTest
@testable import LightEngine

final class ResizeAspectTests: XCTestCase {
    func testFreeResize() {
        XCTAssertEqual(ResizeAspect.resized(width: 100, height: 50, dx: 20, dy: -10, lockAspect: false, minSize: 10), [120, 40])
        XCTAssertEqual(ResizeAspect.resized(width: 100, height: 50, dx: -95, dy: 0, lockAspect: false, minSize: 10), [10, 50])
    }

    func testLockedFollowsBiggerChange() {
        XCTAssertEqual(ResizeAspect.resized(width: 100, height: 50, dx: 50, dy: 5, lockAspect: true, minSize: 10), [150, 75])
        XCTAssertEqual(ResizeAspect.resized(width: 100, height: 50, dx: 10, dy: 25, lockAspect: true, minSize: 10), [150, 75])
        XCTAssertEqual(ResizeAspect.resized(width: 100, height: 50, dx: -20, dy: 0, lockAspect: true, minSize: 10), [80, 40])
    }

    func testLockedMinimumKeepsShape() {
        XCTAssertEqual(ResizeAspect.resized(width: 100, height: 50, dx: -90, dy: 0, lockAspect: true, minSize: 10), [20, 10])
        XCTAssertEqual(ResizeAspect.resized(width: 0, height: 50, dx: 5, dy: 0, lockAspect: true, minSize: 10), [10, 50])
    }
}
