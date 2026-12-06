import XCTest
@testable import LightEngine

final class KelvinMiredTests: XCTestCase {
func testConversions() {
        XCTAssertEqual(KelvinMired.mired(fromKelvin: 5000), 200, accuracy: 1e-9)
        XCTAssertEqual(KelvinMired.kelvin(fromMired: 200), 5000, accuracy: 1e-9)
        XCTAssertEqual(KelvinMired.mired(fromKelvin: 0), 1_000_000, accuracy: 1e-9)
    }

    func testShift() {
        XCTAssertEqual(KelvinMired.shift(kelvin: 5000, byMired: 50), 4000, accuracy: 1e-6)
        XCTAssertEqual(KelvinMired.shift(kelvin: 5000, byMired: -100), 10000, accuracy: 1e-6)
        XCTAssertEqual(KelvinMired.shift(kelvin: 3200, byMired: 0), 3200, accuracy: 1e-6)
    }
}
