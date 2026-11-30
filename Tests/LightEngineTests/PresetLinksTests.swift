import XCTest
@testable import LightEngine

final class PresetLinksTests: XCTestCase {
    private let presets: [String: LinkedPreset] = [
        "Warm": LinkedPreset(base: nil, values: ["Red": 1, "Green": 0.6, "Blue": 0.2]),
        "Warm Dim": LinkedPreset(base: "Warm", values: ["Dimmer": 0.4]),
        "Warm Dim Blue": LinkedPreset(base: "Warm Dim", values: ["Blue": 0.8]),
        "Loop A": LinkedPreset(base: "Loop B", values: [:]),
        "Loop B": LinkedPreset(base: "Loop A", values: [:]),
        "Orphan": LinkedPreset(base: "Gone", values: ["Red": 1]),
    ]

    func testChain() {
        XCTAssertEqual(PresetLinks.chain(presets, name: "Warm Dim Blue"), ["Warm", "Warm Dim", "Warm Dim Blue"])
        XCTAssertEqual(PresetLinks.chain(presets, name: "Warm"), ["Warm"])
        XCTAssertNil(PresetLinks.chain(presets, name: "Loop A"))
        XCTAssertNil(PresetLinks.chain(presets, name: "Orphan"))
        XCTAssertNil(PresetLinks.chain(presets, name: "Nope"))
    }

    func testResolve() {
        XCTAssertEqual(PresetLinks.resolve(presets, name: "Warm Dim Blue"), ["Red": 1, "Green": 0.6, "Blue": 0.8, "Dimmer": 0.4])
        XCTAssertNil(PresetLinks.resolve(presets, name: "Loop B"))
    }
}
