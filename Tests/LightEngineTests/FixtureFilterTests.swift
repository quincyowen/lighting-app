import XCTest
@testable import LightEngine

final class FixtureFilterTests: XCTestCase {
    func testMatches() {
        XCTAssertTrue(FixtureFilter.matches(query: "", name: "Spot 1", type: "Mac Aura", universe: 1, address: 1))
        XCTAssertTrue(FixtureFilter.matches(query: "spot", name: "Spot 1", type: "Mac Aura", universe: 1, address: 1))
        XCTAssertTrue(FixtureFilter.matches(query: "aura u:2", name: "Wash 3", type: "Mac Aura", universe: 2, address: 40))
        XCTAssertFalse(FixtureFilter.matches(query: "aura u:1", name: "Wash 3", type: "Mac Aura", universe: 2, address: 40))
        XCTAssertTrue(FixtureFilter.matches(query: "@40 type:mac", name: "Wash 3", type: "Mac Aura", universe: 2, address: 40))
        XCTAssertFalse(FixtureFilter.matches(query: "type:spot", name: "Spot 1", type: "Mac Aura", universe: 1, address: 1))
        XCTAssertFalse(FixtureFilter.matches(query: "u:x", name: "Spot 1", type: "Mac Aura", universe: 1, address: 1))
        XCTAssertFalse(FixtureFilter.matches(query: "par", name: "Spot 1", type: "Mac Aura", universe: 1, address: 1))
    }
}
