import XCTest
@testable import LightEngine

final class TextContrastTests: XCTestCase {
    func testLuminance() {
        XCTAssertEqual(TextContrast.luminance(r: 1, g: 1, b: 1), 1, accuracy: 1e-9)
        XCTAssertEqual(TextContrast.luminance(r: 0, g: 0, b: 0), 0, accuracy: 1e-12)
        XCTAssertEqual(TextContrast.luminance(r: 1, g: 0, b: 0), 0.2126, accuracy: 1e-9)
        XCTAssertEqual(TextContrast.luminance(r: 0.5, g: 0.5, b: 0.5), 0.21404114048223255, accuracy: 1e-9)
        XCTAssertEqual(TextContrast.luminance(r: 0.02, g: 0.02, b: 0.02), 0.02 / 12.92, accuracy: 1e-12)
    }

    func testRatioAndText() {
        XCTAssertEqual(TextContrast.ratio(1, 0), 21, accuracy: 1e-9)
        XCTAssertEqual(TextContrast.ratio(0, 1), 21, accuracy: 1e-9)
        XCTAssertTrue(TextContrast.prefersBlackText(r: 1, g: 1, b: 0))
        XCTAssertFalse(TextContrast.prefersBlackText(r: 0, g: 0, b: 1))
        XCTAssertTrue(TextContrast.prefersBlackText(r: 0.5, g: 0.5, b: 0.5))
        XCTAssertFalse(TextContrast.prefersBlackText(r: 0.8, g: 0, b: 0))
    }
}
