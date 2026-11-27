import XCTest
@testable import LightEngine

final class PresetUsageTests: XCTestCase {
    let presets = ["p1", "p2", "p3", "p4"]
    let cues: [String: [String]] = ["c2": ["p1", "p3"], "c1": ["p3"], "c3": [], "c4": ["p1", "p1"]]

    func testUnused() {
        XCTAssertEqual(PresetUsage.unused(presetIDs: presets, cuePresets: cues), ["p2", "p4"])
        XCTAssertEqual(PresetUsage.unused(presetIDs: presets, cuePresets: [:]), presets)
    }

    func testCuesUsing() {
        XCTAssertEqual(PresetUsage.cuesUsing("p3", cuePresets: cues), ["c1", "c2"])
        XCTAssertEqual(PresetUsage.cuesUsing("p1", cuePresets: cues), ["c2", "c4"])
        XCTAssertEqual(PresetUsage.cuesUsing("p9", cuePresets: cues), [])
    }

    func testUsageCount() {
        XCTAssertEqual(PresetUsage.usageCount(presetIDs: presets, cuePresets: cues), ["p1": 2, "p2": 0, "p3": 2, "p4": 0])
    }
}
