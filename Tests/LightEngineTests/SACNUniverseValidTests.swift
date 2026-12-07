import XCTest
@testable import LightEngine

final class SACNUniverseValidTests: XCTestCase {
    func testValid() {
        XCTAssertTrue(SACNUniverseValid.isValid(1))
        XCTAssertTrue(SACNUniverseValid.isValid(63999))
        XCTAssertTrue(SACNUniverseValid.isValid(512))
    }

    func testInvalid() {
        XCTAssertFalse(SACNUniverseValid.isValid(0))
        XCTAssertFalse(SACNUniverseValid.isValid(64000))
        XCTAssertFalse(SACNUniverseValid.isValid(-1))
    }
}
