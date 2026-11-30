import XCTest
@testable import LightEngine

final class PresetThumbTests: XCTestCase {
    func testKind() {
        XCTAssertEqual(PresetThumb.kind(["Red": 1, "Pan": 0.5]), "color")
        XCTAssertEqual(PresetThumb.kind(["Tilt": 0.2, "Dimmer": 1]), "position")
        XCTAssertEqual(PresetThumb.kind(["Gobo 1": 0.3]), "gobo")
        XCTAssertEqual(PresetThumb.kind(["Intensity": 0.3]), "dimmer")
        XCTAssertEqual(PresetThumb.kind([:]), "empty")
        XCTAssertEqual(PresetThumb.kind(["Zoom": 0.4]), "other")
    }

    func testSwatch() {
        XCTAssertEqual(PresetThumb.swatch(["Red": 1, "Blue": 0.5]), "#FF0080")
        XCTAssertEqual(PresetThumb.swatch(["Cyan": 1, "Magenta": 0.5]), "#0080FF")
        XCTAssertEqual(PresetThumb.swatch(["red": 2, "green": 1, "Dimmer": 0.5]), "#808000")
        XCTAssertNil(PresetThumb.swatch(["Hue": 0.5]))
        XCTAssertNil(PresetThumb.swatch(["Pan": 0.5]))
    }

    func testDot() {
        XCTAssertEqual(PresetThumb.dot(["Pan": 0.25, "Tilt": 0.75]), [0.25, 0.25])
        XCTAssertEqual(PresetThumb.dot(["TILT": 1]), [0.5, 0])
        XCTAssertNil(PresetThumb.dot(["Red": 1]))
    }
}
