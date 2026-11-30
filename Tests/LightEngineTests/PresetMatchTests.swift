import XCTest
@testable import LightEngine

final class PresetMatchTests: XCTestCase {
    private let presets: [String: [String: Double]] = [
        "Red": ["Red": 1, "Green": 0, "Blue": 0],
        "Red Only": ["Red": 1],
        "Warm": ["Red": 1, "Green": 0.5],
        "Empty": [:],
        "Center": ["Pan": 0.5, "Tilt": 0.5],
    ]

    func testMatchesOrderedByDetail() {
        let current: [String: Double] = ["Red": 1, "Green": 0.002, "Blue": 0, "Pan": 0.5, "Tilt": 0.5]
        XCTAssertEqual(PresetMatch.matches(current: current, presets: presets, tolerance: 0.005), ["Red", "Center", "Red Only"])
        XCTAssertEqual(PresetMatch.best(current: current, presets: presets, tolerance: 0.005), "Red")
    }

    func testToleranceAndMissingKeys() {
        let current: [String: Double] = ["Red": 1, "Green": 0.002, "Blue": 0]
        XCTAssertEqual(PresetMatch.matches(current: current, presets: presets, tolerance: 0), ["Red Only"])
        XCTAssertEqual(PresetMatch.matches(current: ["Red": 1, "Green": 0.5], presets: presets, tolerance: -1), ["Warm", "Red Only"])
        XCTAssertNil(PresetMatch.best(current: [:], presets: presets, tolerance: 1))
    }
}
