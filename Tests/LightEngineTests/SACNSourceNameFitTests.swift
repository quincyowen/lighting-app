import XCTest
@testable import LightEngine

final class SACNSourceNameFitTests: XCTestCase {
    func testASCII() {
        XCTAssertEqual(SACNSourceNameFit.fit("Church Desk"), "Church Desk")
        XCTAssertEqual(SACNSourceNameFit.fit(String(repeating: "x", count: 80)).utf8.count, 63)
    }

    func testMultibyteNotSplit() {
        let s = String(repeating: "a", count: 62) + "é"
        XCTAssertEqual(SACNSourceNameFit.fit(s), String(repeating: "a", count: 62))
        let t = String(repeating: "a", count: 61) + "é"
        XCTAssertEqual(SACNSourceNameFit.fit(t), t)
    }
}
