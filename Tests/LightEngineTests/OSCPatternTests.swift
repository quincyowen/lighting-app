import XCTest
@testable import LightEngine

final class OSCPatternTests: XCTestCase {
    func testComponents() {
        XCTAssertTrue(OSCPattern.matches("Blue", "Blue"))
        XCTAssertFalse(OSCPattern.matches("Blue", "blue"))
        XCTAssertTrue(OSCPattern.matches("Blue*", "Blue_Wash"))
        XCTAssertFalse(OSCPattern.matches("Blue*", "Red"))
        XCTAssertTrue(OSCPattern.matches("*", ""))
        XCTAssertTrue(OSCPattern.matches("a*b*c", "aXXbYc"))
        XCTAssertFalse(OSCPattern.matches("a*b*c", "aXXbY"))
        XCTAssertTrue(OSCPattern.matches("Cue?", "Cue1"))
        XCTAssertFalse(OSCPattern.matches("Cue?", "Cue12"))
        XCTAssertTrue(OSCPattern.matches("Cue[1-3]", "Cue2"))
        XCTAssertFalse(OSCPattern.matches("Cue[1-3]", "Cue4"))
        XCTAssertTrue(OSCPattern.matches("Cue[abc]", "Cueb"))
        XCTAssertTrue(OSCPattern.matches("Cue[!1-3]", "Cue4"))
        XCTAssertFalse(OSCPattern.matches("Cue[!1-3]", "Cue2"))
        XCTAssertTrue(OSCPattern.matches("{Walk_In,Outro}", "Outro"))
        XCTAssertFalse(OSCPattern.matches("{Walk_In,Outro}", "Intro"))
        XCTAssertTrue(OSCPattern.matches("Song_{1,2}*", "Song_2_Verse"))
    }

    func testPaths() {
        XCTAssertTrue(OSCPattern.matchesPath("/live/*/cue/Blue/activate", "/live/Sunday/cue/Blue/activate"))
        XCTAssertFalse(OSCPattern.matchesPath("/live/*/cue/B*/activate", "/live/Sunday/cue/Red/activate"))
        XCTAssertFalse(OSCPattern.matchesPath("/live/*", "/live/Sunday/select"))
    }
}