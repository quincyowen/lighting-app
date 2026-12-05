import XCTest
@testable import LightEngine

final class UniverseTabLabelTests: XCTestCase {
    func testText() {
        XCTAssertEqual(UniverseTabLabel.text(universe: 1, usedChannels: 37, fixtures: 3), "U1 · 37/512 · 3 fixtures")
        XCTAssertEqual(UniverseTabLabel.text(universe: 2, usedChannels: 8, fixtures: 1), "U2 · 8/512 · 1 fixture")
        XCTAssertEqual(UniverseTabLabel.text(universe: 3, usedChannels: 0, fixtures: 0), "U3 · empty")
        XCTAssertEqual(UniverseTabLabel.text(universe: 4, usedChannels: 900, fixtures: 40), "U4 · 512/512 · 40 fixtures")
    }

    func testUsage() {
        XCTAssertEqual(UniverseTabLabel.usage(usedChannels: 256), 0.5, accuracy: 1e-9)
        XCTAssertEqual(UniverseTabLabel.usage(usedChannels: -4), 0)
        XCTAssertEqual(UniverseTabLabel.usage(usedChannels: 600), 1)
    }

    func testLevel() {
        XCTAssertEqual(UniverseTabLabel.level(usedChannels: 100), "ok")
        XCTAssertEqual(UniverseTabLabel.level(usedChannels: 461), "nearly full")
        XCTAssertEqual(UniverseTabLabel.level(usedChannels: 460), "ok")
        XCTAssertEqual(UniverseTabLabel.level(usedChannels: 512), "full")
    }
}
