import XCTest
@testable import LightEngine

final class OSCTemplateFillTests: XCTestCase {
    func testSlug() {
        XCTAssertEqual(OSCTemplateFill.slug("Walk In"), "walk-in")
        XCTAssertEqual(OSCTemplateFill.slug("  Pre-Show  Wash! "), "pre-show-wash")
        XCTAssertEqual(OSCTemplateFill.slug("Caf\u{00E9} #2"), "caf-2")
        XCTAssertEqual(OSCTemplateFill.slug("!!!"), "untitled")
        XCTAssertEqual(OSCTemplateFill.slug("a_b"), "a_b")
    }

    func testFill() {
        XCTAssertEqual(OSCTemplateFill.fill("/lights/<name>/go", name: "Walk In", id: "7"), "/lights/walk-in/go")
        XCTAssertEqual(OSCTemplateFill.fill("/cue/<id>/<name>", name: "A", id: "12"), "/cue/12/a")
        XCTAssertEqual(OSCTemplateFill.fill("/fixed", name: "X", id: "1"), "/fixed")
    }
}
