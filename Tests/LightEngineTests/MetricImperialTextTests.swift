import XCTest
@testable import LightEngine

final class MetricImperialTextTests: XCTestCase {
    func testFeetInches() {
        XCTAssertEqual(MetricImperialText.feetInches(meters: 4.5), "14' 9\"")
        XCTAssertEqual(MetricImperialText.feetInches(meters: 0.3048), "1' 0\"")
        XCTAssertEqual(MetricImperialText.feetInches(meters: -2), "0' 0\"")
    }

    func testText() {
        XCTAssertEqual(MetricImperialText.text(meters: 4.5), "4.50 m (14' 9\")")
        XCTAssertEqual(MetricImperialText.text(meters: 1), "1.00 m (3' 3\")")
        XCTAssertEqual(MetricImperialText.text(meters: .nan), "0.00 m (0' 0\")")
    }
}
