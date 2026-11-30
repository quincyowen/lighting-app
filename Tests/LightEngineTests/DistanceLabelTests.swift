import XCTest
@testable import LightEngine

final class DistanceLabelTests: XCTestCase {
    func testMetric() {
        XCTAssertEqual(DistanceLabel.text(meters: 0.42, imperial: false), "42 cm")
        XCTAssertEqual(DistanceLabel.text(meters: 1, imperial: false), "1.00 m")
        XCTAssertEqual(DistanceLabel.text(meters: 2.5, imperial: false), "2.50 m")
        XCTAssertEqual(DistanceLabel.text(meters: -12.25, imperial: false), "12.25 m")
        XCTAssertEqual(DistanceLabel.text(meters: 0, imperial: false), "0 cm")
    }

    func testImperial() {
        XCTAssertEqual(DistanceLabel.text(meters: 3.048, imperial: true), "10'")
        XCTAssertEqual(DistanceLabel.text(meters: 2.0, imperial: true), "6' 7\"")
        XCTAssertEqual(DistanceLabel.text(meters: 0.2, imperial: true), "8\"")
        XCTAssertEqual(DistanceLabel.text(meters: -2.0, imperial: true), "6' 7\"")
    }
}
