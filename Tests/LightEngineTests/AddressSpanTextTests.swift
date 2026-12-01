import XCTest
@testable import LightEngine

final class AddressSpanTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(AddressSpanText.text(universe: 1, address: 33, count: 16), "1.33–48")
        XCTAssertEqual(AddressSpanText.text(universe: 2, address: 7, count: 1), "2.7")
        XCTAssertEqual(AddressSpanText.text(universe: 1, address: 505, count: 8), "1.505–512")
        XCTAssertEqual(AddressSpanText.text(universe: 1, address: 505, count: 16), "1.505–520 (overflows)")
        XCTAssertEqual(AddressSpanText.text(universe: 0, address: 1, count: 1), "--")
        XCTAssertEqual(AddressSpanText.text(universe: 1, address: 513, count: 1), "--")
        XCTAssertEqual(AddressSpanText.text(universe: 1, address: 1, count: 0), "--")
    }
}
