import XCTest
@testable import LightEngine

final class CuelistNavTests: XCTestCase {
    func testNext() {
        XCTAssertEqual(CuelistNav.next(current: nil, count: 4, skipped: [], end: .stop), 0)
        XCTAssertEqual(CuelistNav.next(current: 1, count: 4, skipped: [], end: .stop), 2)
        XCTAssertNil(CuelistNav.next(current: 3, count: 4, skipped: [], end: .stop))
        XCTAssertEqual(CuelistNav.next(current: 3, count: 4, skipped: [], end: .loop), 0)
        XCTAssertEqual(CuelistNav.next(current: nil, count: 4, skipped: [0, 2], end: .stop), 1)
        XCTAssertEqual(CuelistNav.next(current: 1, count: 4, skipped: [0, 2], end: .stop), 3)
        XCTAssertEqual(CuelistNav.next(current: 3, count: 4, skipped: [0, 2], end: .loop), 1)
        XCTAssertNil(CuelistNav.next(current: nil, count: 2, skipped: [0, 1], end: .loop))
        XCTAssertNil(CuelistNav.next(current: nil, count: 0, skipped: [], end: .loop))
    }

    func testPrevious() {
        XCTAssertEqual(CuelistNav.previous(current: 3, count: 4, skipped: [2], end: .stop), 1)
        XCTAssertEqual(CuelistNav.previous(current: 0, count: 4, skipped: [], end: .stop), 0)
        XCTAssertEqual(CuelistNav.previous(current: 0, count: 4, skipped: [3], end: .loop), 2)
        XCTAssertNil(CuelistNav.previous(current: nil, count: 4, skipped: [], end: .loop))
    }

    func testRestart() {
        XCTAssertEqual(CuelistNav.restart(count: 4, skipped: [0, 2]), 1)
        XCTAssertNil(CuelistNav.restart(count: 0, skipped: []))
    }
}
