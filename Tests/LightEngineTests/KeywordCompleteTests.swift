import XCTest
@testable import LightEngine

final class KeywordCompleteTests: XCTestCase {
    private let words = ["Fixture", "Group", "Goto", "Go", "Off", "Oops", "At", "Full", "GOTO"]

    func testSingleMatch() {
        XCTAssertEqual(KeywordComplete.complete("Fix", keywords: words), "Fixture ")
        XCTAssertEqual(KeywordComplete.complete("Group 1 Got", keywords: words), "Group 1 Goto ")
        XCTAssertEqual(KeywordComplete.complete("fu", keywords: words), "Full ")
    }

    func testSharedPrefix() {
        XCTAssertEqual(KeywordComplete.complete("g", keywords: words), "g")
        XCTAssertEqual(KeywordComplete.complete("Go", keywords: words), "Go")
        XCTAssertEqual(KeywordComplete.complete("At 5 gr", keywords: words), "At 5 Group ")
        XCTAssertEqual(KeywordComplete.complete("o", keywords: ["Off", "Offset", "Oops"]), "o")
        XCTAssertEqual(KeywordComplete.complete("of", keywords: ["Off", "Offset"]), "Off")
    }

    func testNothingToDo() {
        XCTAssertEqual(KeywordComplete.complete("xx", keywords: words), "xx")
        XCTAssertEqual(KeywordComplete.complete("At ", keywords: words), "At ")
        XCTAssertEqual(KeywordComplete.complete("", keywords: words), "")
    }

    func testCandidates() {
        XCTAssertEqual(KeywordComplete.candidates("Fixture 1 go", keywords: words), ["Go", "Goto"])
        XCTAssertEqual(KeywordComplete.candidates("At ", keywords: words), [])
    }
}
