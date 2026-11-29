import XCTest
@testable import LightEngine

final class FaderPickupTests: XCTestCase {
    func testCrossed() {
        XCTAssertTrue(FaderPickup.crossed(previous: 0.25, current: 0.75, target: 0.5))
        XCTAssertFalse(FaderPickup.crossed(previous: 0.25, current: 0.375, target: 0.5))
        XCTAssertTrue(FaderPickup.crossed(previous: 0.5, current: 0.5, target: 0.5))
    }

    func testAccept() {
        XCTAssertTrue(FaderPickup.accept(picked: true, previous: 0, current: 0, target: 1, threshold: 0))
        XCTAssertTrue(FaderPickup.accept(picked: false, previous: 0.125, current: 0.48, target: 0.5, threshold: 0.03))
        XCTAssertFalse(FaderPickup.accept(picked: false, previous: 0.125, current: 0.25, target: 0.5, threshold: 0.03))
        XCTAssertTrue(FaderPickup.accept(picked: false, previous: 0.875, current: 0.375, target: 0.5, threshold: 0))
    }
}
