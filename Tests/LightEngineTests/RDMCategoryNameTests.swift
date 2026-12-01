import XCTest
@testable import LightEngine

final class RDMCategoryNameTests: XCTestCase {
    func testName() {
        XCTAssertEqual(RDMCategoryName.name(0x0000), "Not declared")
        XCTAssertEqual(RDMCategoryName.name(0x0101), "Fixture")
        XCTAssertEqual(RDMCategoryName.name(0x0401), "Atmospheric")
        XCTAssertEqual(RDMCategoryName.name(0x0509), "Dimmer")
        XCTAssertEqual(RDMCategoryName.name(0x0801), "Data distribution")
        XCTAssertEqual(RDMCategoryName.name(0x7100), "Test equipment")
        XCTAssertEqual(RDMCategoryName.name(0x7FFF), "Other")
        XCTAssertEqual(RDMCategoryName.name(0x2000), "Unknown")
        XCTAssertEqual(RDMCategoryName.name(-1), "Invalid")
        XCTAssertEqual(RDMCategoryName.name(0x10000), "Invalid")
    }
}
