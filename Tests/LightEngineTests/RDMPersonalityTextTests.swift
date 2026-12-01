import XCTest
@testable import LightEngine

final class RDMPersonalityTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(RDMPersonalityText.text(current: 2, count: 5, footprint: 16, description: " Standard "), "2/5 · 16 ch · Standard")
        XCTAssertEqual(RDMPersonalityText.text(current: 1, count: 1, footprint: 0, description: "Basic"), "1/1 · Basic")
        XCTAssertEqual(RDMPersonalityText.text(current: 3, count: 4, footprint: 8, description: ""), "3/4 · 8 ch")
        XCTAssertEqual(RDMPersonalityText.text(current: 0, count: 4, footprint: 8, description: "x"), "--")
        XCTAssertEqual(RDMPersonalityText.text(current: 5, count: 4, footprint: 8, description: "x"), "--")
        XCTAssertEqual(RDMPersonalityText.text(current: 1, count: 0, footprint: 8, description: "x"), "--")
    }
}
