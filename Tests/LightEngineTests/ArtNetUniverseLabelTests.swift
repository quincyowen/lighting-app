import XCTest
@testable import LightEngine

final class ArtNetUniverseLabelTests: XCTestCase {
    func testLabel() {
        XCTAssertEqual(ArtNetUniverseLabel.label(universe: 1, oneBased: true), "0:0:0")
        XCTAssertEqual(ArtNetUniverseLabel.label(universe: 17, oneBased: true), "0:1:0")
        XCTAssertEqual(ArtNetUniverseLabel.label(universe: 300, oneBased: false), "1:2:12")
        XCTAssertNil(ArtNetUniverseLabel.label(universe: 0, oneBased: true))
        XCTAssertNil(ArtNetUniverseLabel.label(universe: 32768, oneBased: false))
    }

    func testParse() {
        XCTAssertEqual(ArtNetUniverseLabel.parse("0:1:0", oneBased: true), 17)
        XCTAssertEqual(ArtNetUniverseLabel.parse(" 1.2.12 ", oneBased: false), 300)
        XCTAssertEqual(ArtNetUniverseLabel.parse("5", oneBased: true), 5)
        XCTAssertNil(ArtNetUniverseLabel.parse("0", oneBased: true))
        XCTAssertNil(ArtNetUniverseLabel.parse("0:16:0", oneBased: true))
        XCTAssertNil(ArtNetUniverseLabel.parse("0:1", oneBased: true))
        XCTAssertNil(ArtNetUniverseLabel.parse("a:b:c", oneBased: true))
        XCTAssertEqual(ArtNetUniverseLabel.parse("127:15:15", oneBased: false), 32767)
    }
}
