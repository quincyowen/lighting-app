import XCTest
@testable import LightEngine

final class ArtNetNameFitTests: XCTestCase {
    func testShortAndLong() {
        XCTAssertEqual(ArtNetNameFit.fit("Lighting App Main Desk", long: false), "Lighting App Main")
        XCTAssertEqual(ArtNetNameFit.fit("Lighting App Main Desk", long: true), "Lighting App Main Desk")
        XCTAssertEqual(ArtNetNameFit.fit(String(repeating: "a", count: 70), long: true).count, 63)
    }

    func testDropsNonASCII() {
        XCTAssertEqual(ArtNetNameFit.fit("Café\nDesk", long: false), "CafDesk")
        XCTAssertEqual(ArtNetNameFit.fit("", long: false), "")
    }
}
