import XCTest
@testable import LightEngine

final class FixtureShortNameTests: XCTestCase {
    func testShort() {
        XCTAssertEqual(FixtureShortName.short("Martin MAC Aura XB"), "MAC Aura XB")
        XCTAssertEqual(FixtureShortName.short("Chauvet Professional Rogue R2"), "Rogue R2")
        XCTAssertEqual(FixtureShortName.short("chauvet DJ SlimPAR"), "SlimPAR")
        XCTAssertEqual(FixtureShortName.short("Chauvet Intimidator"), "Intimidator")
        XCTAssertEqual(FixtureShortName.short("Clay Paky Sharpy"), "Sharpy")
        XCTAssertEqual(FixtureShortName.short("  ADJ  Mega Par "), "Mega Par")
        XCTAssertEqual(FixtureShortName.short("Robe"), "Robe")
        XCTAssertEqual(FixtureShortName.short("Generic Par"), "Generic Par")
        XCTAssertEqual(FixtureShortName.short("Robertson Spot"), "Robertson Spot")
    }
}
