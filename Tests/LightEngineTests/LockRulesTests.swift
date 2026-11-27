import XCTest
@testable import LightEngine

final class LockRulesTests: XCTestCase {
    func testTriggerAndEdit() {
        XCTAssertTrue(LockRules.canTrigger(appLocked: false, requiresUnlocked: true))
        XCTAssertTrue(LockRules.canTrigger(appLocked: true, requiresUnlocked: false))
        XCTAssertFalse(LockRules.canTrigger(appLocked: true, requiresUnlocked: true))
        XCTAssertTrue(LockRules.canEdit(appLocked: false))
        XCTAssertFalse(LockRules.canEdit(appLocked: true))
    }

    func testValidPIN() {
        XCTAssertTrue(LockRules.isValidPIN("1234"))
        XCTAssertTrue(LockRules.isValidPIN("12345678"))
        XCTAssertFalse(LockRules.isValidPIN("123"))
        XCTAssertFalse(LockRules.isValidPIN("123456789"))
        XCTAssertFalse(LockRules.isValidPIN("12a4"))
    }

    func testPinMatches() {
        XCTAssertTrue(LockRules.pinMatches("4821", "4821"))
        XCTAssertFalse(LockRules.pinMatches("4820", "4821"))
        XCTAssertFalse(LockRules.pinMatches("48210", "4821"))
        XCTAssertFalse(LockRules.pinMatches("", ""))
    }
}
