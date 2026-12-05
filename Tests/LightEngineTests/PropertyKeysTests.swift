import XCTest
@testable import LightEngine

final class PropertyKeysTests: XCTestCase {
    func testLetters() {
        XCTAssertEqual(PropertyKeys.key(for: "d"), .dimmer)
        XCTAssertEqual(PropertyKeys.key(for: "M"), .misc)
        XCTAssertEqual(PropertyKey.allCases.map(\.rawValue).joined(), "DCGPSZFM")
        XCTAssertNil(PropertyKeys.key(for: "x"))
        XCTAssertNil(PropertyKeys.key(for: "1"))
    }

    func testChannelProperties() {
        XCTAssertEqual(PropertyKeys.property(of: ChannelDef(attribute: "Shutter", kind: .beam)), .shutter)
        XCTAssertEqual(PropertyKeys.property(of: ChannelDef(attribute: "strobe_rate", kind: .intensity)), .shutter)
        XCTAssertEqual(PropertyKeys.property(of: ChannelDef(attribute: "zoom", kind: .beam)), .zoom)
        XCTAssertEqual(PropertyKeys.property(of: ChannelDef(attribute: "focus", kind: .beam)), .focus)
        XCTAssertEqual(PropertyKeys.property(of: ChannelDef(attribute: "iris", kind: .beam)), .misc)
        XCTAssertEqual(PropertyKeys.property(of: ChannelDef(attribute: "fan", kind: .control)), .misc)
        XCTAssertEqual(PropertyKeys.property(of: ChannelDef(attribute: "dimmer", kind: .intensity)), .dimmer)
    }

    func testModeAttributes() throws {
        let mover = try XCTUnwrap(MCPRig.show().fixtureTypes.first { $0.id == "mover" }?.modes.first)
        XCTAssertEqual(PropertyKeys.attributes(.color, in: mover), ["red", "green", "blue"])
        XCTAssertEqual(PropertyKeys.attributes(.position, in: mover), ["pan", "tilt"])
        XCTAssertEqual(PropertyKeys.attributes(.gobo, in: mover), ["gobo_wheel", "gobo_rotation"])
        XCTAssertEqual(PropertyKeys.attributes(.zoom, in: mover), [])
        let beam = FixtureMode(id: "b", name: "B", channels: [
            ChannelDef(attribute: "zoom", kind: .beam), ChannelDef(attribute: "shutter", kind: .beam),
            ChannelDef(attribute: "zoom", kind: .beam), ChannelDef(attribute: "prism", kind: .beam),
        ])
        XCTAssertEqual(PropertyKeys.attributes(.zoom, in: beam), ["zoom"])
        XCTAssertEqual(PropertyKeys.attributes(.shutter, in: beam), ["shutter"])
        XCTAssertEqual(PropertyKeys.attributes(.misc, in: beam), ["prism"])
    }
}
