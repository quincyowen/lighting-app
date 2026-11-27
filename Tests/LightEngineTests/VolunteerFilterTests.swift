import XCTest
@testable import LightEngine

final class VolunteerFilterTests: XCTestCase {
    func testOffAllowsEverything() {
        let f = VolunteerFilter(enabled: false, pages: [2], frames: ["house"], fixtures: ["fw"])
        XCTAssertTrue(f.canUsePage(5))
        XCTAssertTrue(f.canUseButton(page: 5, frame: nil))
        XCTAssertTrue(f.canTouchFixture("mh"))
    }

    func testOnRestricts() {
        let f = VolunteerFilter(enabled: true, pages: [1, 3], frames: ["house", "walkin"], fixtures: ["fw"])
        XCTAssertTrue(f.canUsePage(1))
        XCTAssertFalse(f.canUsePage(2))
        XCTAssertTrue(f.canUseButton(page: 1, frame: "house"))
        XCTAssertFalse(f.canUseButton(page: 1, frame: "band"))
        XCTAssertFalse(f.canUseButton(page: 1, frame: nil))
        XCTAssertFalse(f.canUseButton(page: 2, frame: "house"))
        XCTAssertTrue(f.canTouchFixture("fw"))
        XCTAssertFalse(f.canTouchFixture("mh"))
        XCTAssertEqual(f.visiblePages([3, 2, 1]), [3, 1])
    }

    func testOnWithEmptySets() {
        let f = VolunteerFilter(enabled: true)
        XCTAssertTrue(f.canUseButton(page: 4, frame: nil))
        XCTAssertTrue(f.canTouchFixture("mh"))
        XCTAssertEqual(f.visiblePages([1, 2]), [1, 2])
    }
}
