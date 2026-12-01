import XCTest
@testable import LightEngine

final class OSCTypeTagTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(OSCTypeTagText.text(",ifs"), "int, float, string")
        XCTAssertEqual(OSCTypeTagText.text(",TFN"), "true, false, nil")
        XCTAssertEqual(OSCTypeTagText.text(",bhdt"), "blob, int64, double, timetag")
        XCTAssertEqual(OSCTypeTagText.text(",x"), "?")
        XCTAssertEqual(OSCTypeTagText.text(","), "")
        XCTAssertNil(OSCTypeTagText.text("ifs"))
        XCTAssertNil(OSCTypeTagText.text(""))
    }
}
