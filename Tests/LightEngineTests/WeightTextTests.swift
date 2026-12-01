import XCTest
@testable import LightEngine

final class WeightTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(WeightText.text(kg: 12.5, imperial: false), "12.5 kg")
        XCTAssertEqual(WeightText.text(kg: 12.5, imperial: true), "27.6 lb")
        XCTAssertEqual(WeightText.text(kg: -1, imperial: false), "0.0 kg")
        XCTAssertEqual(WeightText.text(kg: 100, imperial: true), "220.5 lb")
    }

    func testTotal() {
        XCTAssertEqual(WeightText.total([10, 2.5, -3]), 12.5)
        XCTAssertEqual(WeightText.total([]), 0)
    }
}
