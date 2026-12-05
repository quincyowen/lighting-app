import XCTest
@testable import LightEngine

final class CueNameSuggestTests: XCTestCase {
    func testNextCueNumber() {
        XCTAssertEqual(CueNameSuggest.next(existing: []), "Cue 1")
        XCTAssertEqual(CueNameSuggest.next(existing: ["Cue 1", "cue 4", "Warm Wash", "Cue 2"]), "Cue 5")
        XCTAssertEqual(CueNameSuggest.next(existing: ["Cue x", "Cueball 9"]), "Cue 1")
    }

    func testUniqueName() {
        XCTAssertEqual(CueNameSuggest.unique("Wash", existing: ["Wash", "wash 2"]), "Wash 3")
        XCTAssertEqual(CueNameSuggest.unique(" Chorus ", existing: ["Verse"]), "Chorus")
        XCTAssertEqual(CueNameSuggest.unique("Cue 1", existing: []), "Cue 1")
        XCTAssertEqual(CueNameSuggest.unique("Blue", existing: ["blue"]), "Blue 2")
    }
}
