import XCTest
@testable import LightEngine

final class ContactClosureTests: XCTestCase {
    func testPressesAndReleases() {
        XCTAssertEqual(ContactClosure.presses(previous: [false, true, false], current: [true, true, false]), [0])
        XCTAssertEqual(ContactClosure.releases(previous: [false, true, false], current: [true, true, false]), [])
        XCTAssertEqual(ContactClosure.presses(previous: [true], current: [false, true]), [1])
        XCTAssertEqual(ContactClosure.releases(previous: [true], current: [false, true]), [0])
        XCTAssertEqual(ContactClosure.presses(previous: [true, true], current: []), [])
        XCTAssertEqual(ContactClosure.releases(previous: [true, true], current: []), [0, 1])
    }

    func testDebounce() {
        XCTAssertEqual(ContactClosure.debounce([true, false, false, false], stableCount: 3), false)
        XCTAssertNil(ContactClosure.debounce([false, true, true], stableCount: 3))
        XCTAssertNil(ContactClosure.debounce([true, true], stableCount: 3))
        XCTAssertNil(ContactClosure.debounce([], stableCount: 2))
        XCTAssertEqual(ContactClosure.debounce([false, true], stableCount: 0), true)
    }
}
