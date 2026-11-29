import XCTest
@testable import LightEngine

final class WordWrapTests: XCTestCase {
    func testWrap() {
        XCTAssertEqual(WordWrap.wrap("Front wash warm", width: 10), ["Front wash", "warm"])
        XCTAssertEqual(WordWrap.wrap("Walk in\nlook", width: 7), ["Walk in", "look"])
        XCTAssertEqual(WordWrap.wrap("Blackout", width: 3), ["Bla", "cko", "ut"])
        XCTAssertEqual(WordWrap.wrap("a bb ccc", width: 4), ["a bb", "ccc"])
        XCTAssertEqual(WordWrap.wrap("   ", width: 5), [])
        XCTAssertEqual(WordWrap.wrap("go now", width: 0), ["g", "o", "n", "o", "w"])
    }
}
