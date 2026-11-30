import XCTest
@testable import LightEngine

final class FeatureFilterTests: XCTestCase {
    func testGroups() {
        XCTAssertEqual(FeatureFilter.group(of: "Dimmer"), "dimmer")
        XCTAssertEqual(FeatureFilter.group(of: "Intensity"), "dimmer")
        XCTAssertEqual(FeatureFilter.group(of: "Pan Fine"), "position")
        XCTAssertEqual(FeatureFilter.group(of: "Gobo 1 Rotation"), "gobo")
        XCTAssertEqual(FeatureFilter.group(of: "Color Wheel"), "color")
        XCTAssertEqual(FeatureFilter.group(of: "Red"), "color")
        XCTAssertEqual(FeatureFilter.group(of: "Redirect"), "control")
        XCTAssertEqual(FeatureFilter.group(of: "Prism"), "beam")
        XCTAssertEqual(FeatureFilter.group(of: "Strobe Dim"), "dimmer")
        XCTAssertEqual(FeatureFilter.group(of: "Zoom"), "focus")
        XCTAssertEqual(FeatureFilter.group(of: "Reset"), "control")
    }

    func testFiltered() {
        let values: [String: Double] = ["Dimmer": 1, "Pan": 0.5, "Red": 0.2, "Zoom": 0.3]
        XCTAssertEqual(FeatureFilter.filtered(values, keep: ["Position", "color"]), ["Pan": 0.5, "Red": 0.2])
        XCTAssertEqual(FeatureFilter.filtered(values, keep: []), [:])
    }
}
