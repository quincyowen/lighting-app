import XCTest
@testable import LightEngine

final class WhiteMixTests: XCTestCase {
    func testLevels() {
        XCTAssertEqual(WhiteMix.levels(kelvin: 2700).warm, 1, accuracy: 1e-12)
        XCTAssertEqual(WhiteMix.levels(kelvin: 6500).cool, 1, accuracy: 1e-12)
        XCTAssertEqual(WhiteMix.levels(kelvin: 4000).cool, 0.555921, accuracy: 1e-6)
        XCTAssertEqual(WhiteMix.levels(kelvin: 4000).warm, 0.444079, accuracy: 1e-6)
        XCTAssertEqual(WhiteMix.levels(kelvin: 1000).cool, 0, accuracy: 1e-12)
        XCTAssertEqual(WhiteMix.levels(kelvin: 9000).cool, 1, accuracy: 1e-12)
        XCTAssertEqual(WhiteMix.levels(kelvin: 3000, warm: 3000, cool: 3000).warm, 1)
    }
}
