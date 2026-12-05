import XCTest
@testable import LightEngine

final class SongSectionLabelTests: XCTestCase {
    func testExpand() {
        XCTAssertEqual(SongSectionLabel.expand("V1"), "Verse 1")
        XCTAssertEqual(SongSectionLabel.expand(" pc "), "Pre-Chorus")
        XCTAssertEqual(SongSectionLabel.expand("C2"), "Chorus 2")
        XCTAssertEqual(SongSectionLabel.expand("Bridge"), "Bridge")
        XCTAssertEqual(SongSectionLabel.expand("Tag 2"), "Tag 2")
        XCTAssertEqual(SongSectionLabel.expand("Vamp"), "Vamp")
        XCTAssertEqual(SongSectionLabel.expand("12"), "12")
        XCTAssertEqual(SongSectionLabel.expand("INST"), "Instrumental")
    }

    func testDefaultEnergy() {
        XCTAssertEqual(SongSectionLabel.defaultEnergy("C2"), 0.75)
        XCTAssertEqual(SongSectionLabel.defaultEnergy("b"), 0.9)
        XCTAssertEqual(SongSectionLabel.defaultEnergy("Verse 3"), 0.4)
        XCTAssertEqual(SongSectionLabel.defaultEnergy("ending"), 0.25)
        XCTAssertEqual(SongSectionLabel.defaultEnergy("Vamp"), 0.5)
    }
}
