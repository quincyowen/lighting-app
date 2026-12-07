import XCTest
@testable import LightEngine

final class ShowFileVersionCheckTests: XCTestCase {
    func testVersions() {
        XCTAssertEqual(ShowFileVersionCheck.format, "lighting-show")
        XCTAssertEqual(ShowFileVersionCheck.check(format: "lighting-show", version: 3, current: 3), .ok)
        XCTAssertEqual(ShowFileVersionCheck.check(format: "lighting-show", version: 1, current: 3), .needsUpgrade(from: 1))
        XCTAssertEqual(ShowFileVersionCheck.check(format: "lighting-show", version: 4, current: 3), .tooNew(version: 4))
        XCTAssertEqual(ShowFileVersionCheck.check(format: "lighting-show", version: nil, current: 3), .needsUpgrade(from: 0))
    }

    func testNotAShow() {
        XCTAssertEqual(ShowFileVersionCheck.check(format: nil, version: 3, current: 3), .notAShow)
        XCTAssertEqual(ShowFileVersionCheck.check(format: "Lighting-Show", version: 3, current: 3), .notAShow)
        XCTAssertEqual(ShowFileVersionCheck.check(format: "lighting-show", version: 0, current: 3), .notAShow)
    }
}
