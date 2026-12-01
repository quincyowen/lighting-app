import XCTest
@testable import LightEngine

final class MIDICCNameTests: XCTestCase {
    func testName() {
        XCTAssertEqual(MIDICCName.name(0), "Bank Select")
        XCTAssertEqual(MIDICCName.name(7), "Volume")
        XCTAssertEqual(MIDICCName.name(11), "Expression")
        XCTAssertEqual(MIDICCName.name(32), "Bank Select LSB")
        XCTAssertEqual(MIDICCName.name(64), "Sustain")
        XCTAssertEqual(MIDICCName.name(121), "Reset All Controllers")
        XCTAssertEqual(MIDICCName.name(123), "All Notes Off")
        XCTAssertEqual(MIDICCName.name(3), "CC 3")
        XCTAssertEqual(MIDICCName.name(127), "CC 127")
        XCTAssertEqual(MIDICCName.name(128), "Invalid")
        XCTAssertEqual(MIDICCName.name(-1), "Invalid")
    }
}
