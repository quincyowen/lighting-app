import XCTest
@testable import LightEngine

final class MIDIPressReleaseTests: XCTestCase {
    func testNotes() {
        XCTAssertEqual(MIDIPressRelease.isPress(status: 0x90, data2: 100), true)
        XCTAssertEqual(MIDIPressRelease.isPress(status: 0x93, data2: 0), false)
        XCTAssertEqual(MIDIPressRelease.isPress(status: 0x85, data2: 64), false)
    }

    func testControlAndOther() {
        XCTAssertEqual(MIDIPressRelease.isPress(status: 0xB0, data2: 127), true)
        XCTAssertEqual(MIDIPressRelease.isPress(status: 0xB0, data2: 63), false)
        XCTAssertNil(MIDIPressRelease.isPress(status: 0xE0, data2: 64))
        XCTAssertNil(MIDIPressRelease.isPress(status: 0xF8, data2: 0))
    }
}
