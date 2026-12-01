import XCTest
@testable import LightEngine

final class ToggleListTests: XCTestCase {
    func testToggled() {
        XCTAssertEqual(ToggleList.toggled([1, 2, 3], 2), [1, 3])
        XCTAssertEqual(ToggleList.toggled([1, 3], 2), [1, 3, 2])
        XCTAssertEqual(ToggleList.toggled([2, 1, 2], 2), [1])
    }

    func testSet() {
        XCTAssertEqual(ToggleList.set([1, 2], ids: [3, 2, 3, 4], on: true), [1, 2, 3, 4])
        XCTAssertEqual(ToggleList.set([1, 2, 3, 4], ids: [2, 4, 9], on: false), [1, 3])
    }
}
