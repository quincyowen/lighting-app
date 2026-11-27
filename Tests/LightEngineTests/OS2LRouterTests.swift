import XCTest
@testable import LightEngine

final class OS2LRouterTests: XCTestCase {
    func testBeat() {
        var s = OS2LState()
        XCTAssertTrue(OS2LRouter.apply(.beat(change: true, pos: 12, bpm: 128, strength: 1), to: &s))
        XCTAssertEqual(s.bpm, 128)
        XCTAssertEqual(s.beatPos, 12)
        XCTAssertTrue(OS2LRouter.apply(.beat(change: false, pos: 13, bpm: 0, strength: 0.5), to: &s))
        XCTAssertEqual(s.bpm, 128)
        XCTAssertEqual(s.beatPos, 13)
    }

    func testButtonsAndCommands() {
        var s = OS2LState()
        XCTAssertFalse(OS2LRouter.apply(.button(name: "strobe", on: true), to: &s))
        XCTAssertFalse(OS2LRouter.apply(.command(id: 4, param: 0.25), to: &s))
        XCTAssertFalse(OS2LRouter.apply(.button(name: "strobe", on: false), to: &s))
        XCTAssertEqual(s.buttons, ["strobe": false])
        XCTAssertEqual(s.commands, [4: 0.25])
        XCTAssertEqual(s.bpm, 0)
    }
}
