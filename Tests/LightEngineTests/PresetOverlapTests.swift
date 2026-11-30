import XCTest
@testable import LightEngine

final class PresetOverlapTests: XCTestCase {
    let red: [String: Set<String>] = ["Wash 1": ["red", "green", "blue"], "Wash 2": ["red", "green", "blue"], "Spot 1": ["color"]]
    let focus: [String: Set<String>] = ["Wash 1": ["pan", "tilt", "zoom"], "Spot 1": ["pan", "tilt", "color"]]
    let warm: [String: Set<String>] = ["Wash 1": ["red", "green", "blue", "dimmer"]]

    func testOverlap() {
        XCTAssertEqual(PresetOverlap.overlap(red, focus), ["Spot 1": ["color"]])
        XCTAssertEqual(PresetOverlap.overlap(red, warm), ["Wash 1": ["blue", "green", "red"]])
        XCTAssertEqual(PresetOverlap.overlap(focus, warm), [:])
    }

    func testWinner() {
        let active = [(name: "Red", values: red), (name: "Focus", values: focus), (name: "Warm", values: warm)]
        XCTAssertEqual(PresetOverlap.winner(fixture: "Wash 1", property: "red", presets: active), "Warm")
        XCTAssertEqual(PresetOverlap.winner(fixture: "Spot 1", property: "color", presets: active), "Focus")
        XCTAssertEqual(PresetOverlap.winner(fixture: "Wash 2", property: "green", presets: active), "Red")
        XCTAssertNil(PresetOverlap.winner(fixture: "Wash 2", property: "pan", presets: active))
    }
}
