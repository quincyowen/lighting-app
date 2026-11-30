import XCTest
@testable import LightEngine

final class KeyRepeatTests: XCTestCase {
    func testCount() {
        XCTAssertEqual(KeyRepeat.count(held: 0.4), 0)
        XCTAssertEqual(KeyRepeat.count(held: 0.5), 1)
        XCTAssertEqual(KeyRepeat.count(held: 0.59), 1)
        XCTAssertEqual(KeyRepeat.count(held: 0.6), 2)
        XCTAssertEqual(KeyRepeat.count(held: 1.0), 6)
        XCTAssertEqual(KeyRepeat.count(held: 2, delay: 1, interval: 0), 1)
        XCTAssertEqual(KeyRepeat.count(held: 0.3, delay: 0.25, interval: 0.025), 3)
    }

    func testStep() {
        XCTAssertEqual(KeyRepeat.step(shift: false, option: false), 1)
        XCTAssertEqual(KeyRepeat.step(shift: true, option: false), 10)
        XCTAssertEqual(KeyRepeat.step(shift: true, option: true), 0.1)
        XCTAssertEqual(KeyRepeat.step(shift: false, option: true, fine: 0.5), 0.5)
    }
}
