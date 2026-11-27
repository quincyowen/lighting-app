import XCTest
@testable import LightEngine

final class BindingAuditTests: XCTestCase {
    let bindings = [
        MIDIBinding(channel: 16, note: 0, action: .go, playbackID: "wash"),
        MIDIBinding(channel: 16, note: 1, action: .flash),
        MIDIBinding(channel: 17, note: 2, action: .blackout),
        MIDIBinding(channel: 1, note: 3, action: .cue, cueName: ""),
        MIDIBinding(channel: 1, note: 4, action: .page),
        MIDIBinding(channel: 1, note: 5, action: .page, livePage: 2),
        MIDIBinding(channel: 1, note: 6, action: .blackout, livePage: 3),
        MIDIBinding(channel: 2, note: 7, action: .toggle, playbackID: ""),
    ]

    func testIncomplete() {
        XCTAssertEqual(BindingAudit.incomplete(bindings), [1, 2, 3, 4, 7])
        XCTAssertEqual(BindingAudit.incomplete([]), [])
    }

    func testActiveOnVisiblePages() {
        XCTAssertEqual(BindingAudit.active(bindings, visiblePages: [2]), [0, 1, 2, 3, 4, 5, 7])
        XCTAssertEqual(BindingAudit.active(bindings, visiblePages: [3]), [0, 1, 2, 3, 4, 6, 7])
    }
}
