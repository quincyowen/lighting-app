import XCTest
@testable import LightEngine

final class NameBadgeTests: XCTestCase {
    func testInitials() {
        XCTAssertEqual(NameBadge.initials("front wash"), "FW")
        XCTAssertEqual(NameBadge.initials("Moving-Head spot left"), "MH")
        XCTAssertEqual(NameBadge.initials("led_bar"), "LB")
        XCTAssertEqual(NameBadge.initials("par"), "PA")
        XCTAssertEqual(NameBadge.initials("x"), "X")
        XCTAssertEqual(NameBadge.initials("  - "), "?")
    }
}
