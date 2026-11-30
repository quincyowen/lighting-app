import XCTest
@testable import LightEngine

final class ScaleBarTests: XCTestCase {
    func testNice() {
        XCTAssertEqual(ScaleBar.nice(7.3), 5, accuracy: 1e-12)
        XCTAssertEqual(ScaleBar.nice(10), 10, accuracy: 1e-12)
        XCTAssertEqual(ScaleBar.nice(199), 100, accuracy: 1e-12)
        XCTAssertEqual(ScaleBar.nice(0.34), 0.2, accuracy: 1e-12)
        XCTAssertEqual(ScaleBar.nice(0.0042), 0.002, accuracy: 1e-12)
        XCTAssertEqual(ScaleBar.nice(0), 0)
    }

    func testBar() {
        let b = ScaleBar.bar(pixelsPerMeter: 40, maxPixels: 150)
        XCTAssertEqual(b[0], 2, accuracy: 1e-12)
        XCTAssertEqual(b[1], 80, accuracy: 1e-9)
        XCTAssertEqual(ScaleBar.bar(pixelsPerMeter: 0, maxPixels: 150), [0, 0])
    }

    func testLabel() {
        XCTAssertEqual(ScaleBar.label(5), "5 m")
        XCTAssertEqual(ScaleBar.label(0.5), "50 cm")
        XCTAssertEqual(ScaleBar.label(0.002), "2 mm")
    }
}
