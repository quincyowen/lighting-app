import XCTest
@testable import LightEngine

final class PageCycleTests: XCTestCase {
    let hidden = [false, true, false, true, false]

    func testNext() {
        XCTAssertEqual(PageCycle.next(from: 0, hidden: hidden), 2)
        XCTAssertEqual(PageCycle.next(from: 4, hidden: hidden), 0)
        XCTAssertEqual(PageCycle.next(from: 0, hidden: hidden, forward: false), 4)
        XCTAssertEqual(PageCycle.next(from: 2, hidden: hidden, forward: false), 0)
        XCTAssertEqual(PageCycle.next(from: 1, hidden: [true, false, true]), 1)
        XCTAssertNil(PageCycle.next(from: 0, hidden: [true, true]))
        XCTAssertNil(PageCycle.next(from: 0, hidden: []))
    }

    func testJump() {
        XCTAssertEqual(PageCycle.jump(to: 3, hidden: hidden), 2)
        XCTAssertNil(PageCycle.jump(to: 2, hidden: hidden))
        XCTAssertNil(PageCycle.jump(to: 6, hidden: hidden))
        XCTAssertNil(PageCycle.jump(to: 0, hidden: hidden))
    }
}
