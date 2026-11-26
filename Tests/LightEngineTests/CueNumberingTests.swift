import XCTest
@testable import LightEngine

final class CueNumberingTests: XCTestCase {
    func testSplit() {
        let a = CueNumbering.split("001 Intro")
        XCTAssertEqual(a.number, 1); XCTAssertEqual(a.title, "Intro"); XCTAssertEqual(a.width, 3)
        let b = CueNumbering.split("Intro")
        XCTAssertNil(b.number); XCTAssertEqual(b.title, "Intro"); XCTAssertEqual(b.width, 0)
        let c = CueNumbering.split("12 Song Two")
        XCTAssertEqual(c.number, 12); XCTAssertEqual(c.title, "Song Two"); XCTAssertEqual(c.width, 2)
        let d = CueNumbering.split("001Intro")
        XCTAssertNil(d.number); XCTAssertEqual(d.title, "001Intro")
    }

    func testRenumberAndRemove() {
        XCTAssertEqual(CueNumbering.renumber(["001 Intro", "Walk", "007 Song"]), ["001 Intro", "002 Walk", "003 Song"])
        XCTAssertEqual(CueNumbering.renumber(["A", "B"], width: 2), ["01 A", "02 B"])
        XCTAssertEqual(CueNumbering.removeNumbers(["001 Intro", "Walk", "007 Song"]), ["Intro", "Walk", "Song"])
    }

    func testNextName() {
        XCTAssertEqual(CueNumbering.nextName(after: "004 Verse", title: "Chorus"), "005 Chorus")
        XCTAssertEqual(CueNumbering.nextName(after: "Verse", title: "Chorus"), "Chorus")
        XCTAssertEqual(CueNumbering.nextName(after: "9 A", title: "B"), "10 B")
        XCTAssertEqual(CueNumbering.nextName(after: "099 A", title: "B"), "100 B")
    }
}