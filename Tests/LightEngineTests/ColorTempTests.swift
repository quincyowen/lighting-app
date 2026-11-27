import XCTest
@testable import LightEngine

final class ColorTempTests: XCTestCase {
    func testMired() {
        XCTAssertEqual(ColorTemp.mired(5000), 200)
        XCTAssertEqual(ColorTemp.mired(0), 0)
        XCTAssertEqual(ColorTemp.shift(from: 5000, to: 2500), 200)
        XCTAssertEqual(ColorTemp.shift(from: 2500, to: 5000), -200)
    }

    func testSlider() {
        XCTAssertEqual(ColorTemp.slider(kelvin: 4500, minK: 2700, maxK: 6300), 0.5)
        XCTAssertEqual(ColorTemp.slider(kelvin: 2000, minK: 2700, maxK: 6300), 0)
        XCTAssertEqual(ColorTemp.slider(kelvin: 9000, minK: 2700, maxK: 6300), 1)
        XCTAssertEqual(ColorTemp.slider(kelvin: 4000, minK: 5000, maxK: 5000), 0)
    }
}
