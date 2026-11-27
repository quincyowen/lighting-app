import XCTest
@testable import LightEngine

final class SnapshotPresetTests: XCTestCase {
    func k(_ f: String, _ a: String) -> FixtureAttribute { FixtureAttribute(fixture: f, attribute: a) }

    var levels: [FixtureAttribute: Double] {
        [k("fw", "dimmer"): 1, k("fw", "red"): 0.5, k("sp", "dimmer"): 0.2, k("mh", "pan"): 0.25]
    }

    func testCaptureAll() {
        XCTAssertEqual(SnapshotPreset.capture(levels: levels, fixtures: ["fw", "mh"], attributes: nil),
                       ["fw": ["dimmer": 1, "red": 0.5], "mh": ["pan": 0.25]])
    }

    func testCaptureSomeAttributes() {
        XCTAssertEqual(SnapshotPreset.capture(levels: levels, fixtures: ["fw", "sp", "mh"], attributes: ["dimmer"]),
                       ["fw": ["dimmer": 1], "sp": ["dimmer": 0.2]])
        XCTAssertEqual(SnapshotPreset.capture(levels: levels, fixtures: [], attributes: nil), [:])
    }

    func testApply() {
        var out: [FixtureAttribute: Double] = [k("fw", "dimmer"): 0]
        SnapshotPreset.apply(["fw": ["dimmer": 0.8], "sp": ["red": 1]], to: &out)
        XCTAssertEqual(out, [k("fw", "dimmer"): 0.8, k("sp", "red"): 1])
    }
}
