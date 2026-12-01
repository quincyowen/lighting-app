import XCTest
@testable import LightEngine

final class MMCNameTests: XCTestCase {
    func testName() {
        XCTAssertEqual(MMCName.name(1), "Stop")
        XCTAssertEqual(MMCName.name(2), "Play")
        XCTAssertEqual(MMCName.name(5), "Rewind")
        XCTAssertEqual(MMCName.name(9), "Pause")
        XCTAssertEqual(MMCName.name(0x0D), "MMC Reset")
        XCTAssertEqual(MMCName.name(0x44), "Locate")
        XCTAssertEqual(MMCName.name(0x0C), "Command 0x0C")
        XCTAssertEqual(MMCName.name(0), "Command 0x00")
        XCTAssertEqual(MMCName.name(128), "Invalid")
        XCTAssertEqual(MMCName.name(-1), "Invalid")
    }
}
