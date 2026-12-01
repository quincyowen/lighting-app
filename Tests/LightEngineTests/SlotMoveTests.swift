import XCTest
@testable import LightEngine

final class SlotMoveTests: XCTestCase {
    func testMoveSwapCopy() {
        let slots = [1: "Intro", 2: "Verse", 5: "Blackout"]
        XCTAssertEqual(SlotMove.moved(slots, from: 1, to: 3, copy: false), [2: "Verse", 3: "Intro", 5: "Blackout"])
        XCTAssertEqual(SlotMove.moved(slots, from: 1, to: 2, copy: false), [1: "Verse", 2: "Intro", 5: "Blackout"])
        XCTAssertEqual(SlotMove.moved(slots, from: 5, to: 1, copy: true), [1: "Blackout", 2: "Verse", 5: "Blackout"])
        XCTAssertEqual(SlotMove.moved(slots, from: 4, to: 1, copy: false), slots)
        XCTAssertEqual(SlotMove.moved(slots, from: 2, to: 2, copy: true), slots)
    }
}
