import XCTest
@testable import LightEngine

final class ShortcutClashTests: XCTestCase {
    func testNormalize() {
        XCTAssertEqual(ShortcutClash.normalize("Shift+Cmd+G"), "shift+cmd+g")
        XCTAssertEqual(ShortcutClash.normalize("command + shift + g"), "shift+cmd+g")
        XCTAssertEqual(ShortcutClash.normalize("alt+ctrl+Space"), "ctrl+opt+space")
        XCTAssertEqual(ShortcutClash.normalize("cmd+cmd+k"), "cmd+k")
        XCTAssertEqual(ShortcutClash.normalize("G"), "g")
        XCTAssertNil(ShortcutClash.normalize("hyper+g"))
        XCTAssertNil(ShortcutClash.normalize(""))
    }

    func testClashes() {
        let b: [(action: String, chord: String)] = [("Go", "cmd+g"), ("Grid", "Command+G"), ("Blackout", "b"), ("Go", "CMD+g"), ("Bump", "B"), ("x", "bogus+q"), ("Solo", "s")]
        XCTAssertEqual(ShortcutClash.clashes(b), [ChordClash(chord: "b", actions: ["Blackout", "Bump"]), ChordClash(chord: "cmd+g", actions: ["Go", "Grid"])])
        XCTAssertEqual(ShortcutClash.clashes([("Go", "g"), ("Go", "G")]), [])
    }
}
