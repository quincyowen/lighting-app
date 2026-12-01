import XCTest
@testable import LightEngine

final class StartCodeNameTests: XCTestCase {
    func testName() {
        XCTAssertEqual(StartCodeName.name(0), "Dimmer data")
        XCTAssertEqual(StartCodeName.name(0xCC), "RDM")
        XCTAssertEqual(StartCodeName.name(0xDD), "Per-address priority")
        XCTAssertEqual(StartCodeName.name(0x17), "Text")
        XCTAssertEqual(StartCodeName.name(0xCF), "System info")
        XCTAssertEqual(StartCodeName.name(0x91), "Manufacturer ID")
        XCTAssertEqual(StartCodeName.name(0x0A), "Alternate 0x0A")
        XCTAssertEqual(StartCodeName.name(256), "Invalid")
        XCTAssertEqual(StartCodeName.name(-1), "Invalid")
    }
}
