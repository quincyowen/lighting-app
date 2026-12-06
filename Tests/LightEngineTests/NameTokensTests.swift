import XCTest
@testable import LightEngine

final class NameTokensTests: XCTestCase {
    func testSplit() {
        XCTAssertEqual(NameTokens.tokens("Gobo 3 (Dots)"), ["gobo", "3", "dots"])
        XCTAssertEqual(NameTokens.tokens("Star_Breakup-2"), ["star", "breakup", "2"])
        XCTAssertEqual(NameTokens.tokens("MAC Aura XB"), ["mac", "aura", "xb"])
    }

    func testEmpty() {
        XCTAssertEqual(NameTokens.tokens(""), [])
        XCTAssertEqual(NameTokens.tokens(" -- () "), [])
    }
}
