import XCTest
@testable import LightEngine

final class OSCAddressCheckTests: XCTestCase {
    func testValid() {
        XCTAssertTrue(OSCAddressCheck.isValid("/cue/1/go"))
        XCTAssertTrue(OSCAddressCheck.isValid("/x"))
        XCTAssertTrue(OSCAddressCheck.isValid("/fader-1_level.2"))
    }

    func testInvalid() {
        XCTAssertFalse(OSCAddressCheck.isValid("cue/1"))
        XCTAssertFalse(OSCAddressCheck.isValid("/"))
        XCTAssertFalse(OSCAddressCheck.isValid("/cue//go"))
        XCTAssertFalse(OSCAddressCheck.isValid("/cue/"))
        XCTAssertFalse(OSCAddressCheck.isValid("/cue 1"))
        XCTAssertFalse(OSCAddressCheck.isValid("/cue/*"))
        XCTAssertFalse(OSCAddressCheck.isValid("/cue/{1,2}"))
        XCTAssertFalse(OSCAddressCheck.isValid("/cüe"))
        XCTAssertFalse(OSCAddressCheck.isValid("/a#b"))
    }
}
