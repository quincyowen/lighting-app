import XCTest
@testable import LightEngine

final class DMXOwnerTests: XCTestCase {
    private let fixtures = [
        OwnerFixture(name: "Spot 3", universe: 1, address: 33, channels: ["Pan", "Tilt", "Dimmer"]),
        OwnerFixture(name: "Wash 1", universe: 1, address: 35, channels: ["Dimmer", "Red"]),
        OwnerFixture(name: "Par", universe: 2, address: 1, channels: ["Dimmer"]),
        OwnerFixture(name: "Empty", universe: 1, address: 40, channels: []),
    ]

    func testLookup() {
        XCTAssertEqual(DMXOwner.lookup(fixtures, universe: 1, address: 34), "Spot 3 · Tilt")
        XCTAssertEqual(DMXOwner.lookup(fixtures, universe: 1, address: 35), "Spot 3 · Dimmer")
        XCTAssertEqual(DMXOwner.lookup(fixtures, universe: 1, address: 36), "Wash 1 · Red")
        XCTAssertEqual(DMXOwner.lookup(fixtures, universe: 2, address: 1), "Par · Dimmer")
        XCTAssertNil(DMXOwner.lookup(fixtures, universe: 1, address: 37))
        XCTAssertNil(DMXOwner.lookup(fixtures, universe: 1, address: 40))
        XCTAssertNil(DMXOwner.lookup(fixtures, universe: 3, address: 34))
    }

    func testOwners() {
        XCTAssertEqual(DMXOwner.owners(fixtures, universe: 1, address: 35), ["Spot 3", "Wash 1"])
        XCTAssertEqual(DMXOwner.owners(fixtures, universe: 1, address: 1), [])
    }
}
