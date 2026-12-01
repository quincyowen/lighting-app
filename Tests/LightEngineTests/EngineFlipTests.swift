import XCTest
@testable import LightEngine

final class EngineFlipTests: XCTestCase {
    private func engine() throws -> Engine {
        let type = FixtureType(id: "mh", name: "Mover", modes: [
            FixtureMode(id: "m", name: "M", channels: [
                ChannelDef(attribute: "dimmer", kind: .intensity),
                ChannelDef(attribute: "pan", kind: .position),
                ChannelDef(attribute: "tilt", kind: .position),
            ]),
        ])
        let show = Show(
            name: "Flip",
            fixtureTypes: [type],
            fixtures: [Fixture(id: "m1", typeID: "mh", modeID: "m", universe: 1, address: 1)],
            cues: [],
            playbacks: [],
            pages: []
        )
        return try Engine(show: show)
    }

    func testFlipWritesProgrammer() throws {
        let e = try engine()
        e.setProgrammerEnabled(true)
        try e.setProgrammer(fixture: "m1", attribute: "pan", value: 0.75)
        try e.setProgrammer(fixture: "m1", attribute: "tilt", value: 0.6)
        XCTAssertTrue(try e.flipPosition(fixture: "m1"))
        XCTAssertEqual(e.value(fixture: "m1", attribute: "pan")!, 0.4166666667, accuracy: 1e-6)
        XCTAssertEqual(e.value(fixture: "m1", attribute: "tilt")!, 0.4, accuracy: 1e-6)
        XCTAssertTrue(try e.flipPosition(fixture: "m1"))
        XCTAssertEqual(e.value(fixture: "m1", attribute: "pan")!, 0.75, accuracy: 1e-6)
        XCTAssertEqual(e.value(fixture: "m1", attribute: "tilt")!, 0.6, accuracy: 1e-6)
    }

    func testOutOfRangeAndUnknown() throws {
        let e = try engine()
        e.setProgrammerEnabled(true)
        try e.setProgrammer(fixture: "m1", attribute: "pan", value: 0.6)
        XCTAssertFalse(try e.flipPosition(fixture: "m1", panRange: 200))
        XCTAssertEqual(e.value(fixture: "m1", attribute: "pan")!, 0.6, accuracy: 1e-6)
        XCTAssertThrowsError(try e.flipPosition(fixture: "nope"))
    }
}
