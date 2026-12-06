import XCTest
@testable import LightEngine

final class UniverseFillTextTests: XCTestCase {
func testText() {
        XCTAssertEqual(UniverseFillText.text(used: 128, size: 512), "128 of 512 (25%)")
        XCTAssertEqual(UniverseFillText.text(used: 0, size: 512), "0 of 512 (0%)")
        XCTAssertEqual(UniverseFillText.text(used: 1, size: 3), "1 of 3 (33%)")
    }

    func testClampAndDegenerate() {
        XCTAssertEqual(UniverseFillText.text(used: 600, size: 512), "512 of 512 (100%)")
        XCTAssertEqual(UniverseFillText.text(used: -4, size: 512), "0 of 512 (0%)")
        XCTAssertEqual(UniverseFillText.text(used: 5, size: 0), "0 of 0 (0%)")
    }
}
