import XCTest
@testable import LightEngine

final class EffectsProgrammerTests: XCTestCase {
    private func sine(_ id: String, _ fixture: String, phase: Double = 0.25) -> Effect {
        Effect(id: id, attributes: [FixtureAttribute(fixture: fixture, attribute: "dimmer")], waveform: .sine, speedHz: 1, size: 0.2, phase: phase)
    }

    func testEffectModulatesProgrammerValue() throws {
        let e = try MCPRig.engine()
        e.time = 0
        e.trySetProgrammer(fixture: "w1", attribute: "dimmer", value: 0.5)
        e.setProgrammerEnabled(true)
        e.setEffect(sine("pulse", "w1"))
        e.tick()
        XCTAssertEqual(try XCTUnwrap(e.value(fixture: "w1", attribute: "dimmer")), 0.7, accuracy: 0.001)
        e.time = 0.5
        e.tick()
        XCTAssertEqual(try XCTUnwrap(e.value(fixture: "w1", attribute: "dimmer")), 0.3, accuracy: 0.001)
        e.removeEffect("pulse")
        e.tick()
        XCTAssertEqual(try XCTUnwrap(e.value(fixture: "w1", attribute: "dimmer")), 0.5, accuracy: 0.001)
    }

    func testClampAndBlackoutStillApply() throws {
        let e = try MCPRig.engine()
        e.time = 0
        e.trySetProgrammer(fixture: "w1", attribute: "dimmer", value: 0.95)
        e.setProgrammerEnabled(true)
        e.setEffect(sine("pulse", "w1"))
        e.tick()
        XCTAssertEqual(try XCTUnwrap(e.value(fixture: "w1", attribute: "dimmer")), 1.0, accuracy: 0.001)
        e.setBlackout(true)
        e.tick()
        XCTAssertEqual(try XCTUnwrap(e.value(fixture: "w1", attribute: "dimmer")), 0, accuracy: 0.001)
    }

    func testPlaybackValuesAndOtherFixturesAreUnchanged() throws {
        let e = try MCPRig.engine()
        e.time = 0
        try e.go("p1")
        e.trySetProgrammer(fixture: "m1", attribute: "dimmer", value: 0.4)
        e.setProgrammerEnabled(true)
        e.setEffect(sine("a", "w1"))
        e.setEffect(sine("b", "m1"))
        e.tick()
        XCTAssertEqual(try XCTUnwrap(e.value(fixture: "w1", attribute: "dimmer")), 0.7, accuracy: 0.001, "cue value + effect, as before")
        XCTAssertEqual(try XCTUnwrap(e.value(fixture: "m1", attribute: "dimmer")), 0.6, accuracy: 0.001, "programmer value + effect")
        XCTAssertEqual(try XCTUnwrap(e.value(fixture: "m2", attribute: "dimmer")), 0, accuracy: 0.001)
    }

    func testProgrammerIgnoredWhenDisabledOrBlind() throws {
        let e = try MCPRig.engine()
        e.time = 0
        e.trySetProgrammer(fixture: "w1", attribute: "dimmer", value: 0.5)
        e.setProgrammerEnabled(false)
        e.setEffect(sine("pulse", "w1"))
        e.tick()
        XCTAssertEqual(try XCTUnwrap(e.value(fixture: "w1", attribute: "dimmer")), 0.2, accuracy: 0.001, "programmer off: effect on the default level only")
    }
}
