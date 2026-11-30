import XCTest
@testable import LightEngine

final class BankProgramTests: XCTestCase {
    func testBankAndProgram() {
        var t = BankProgram()
        XCTAssertEqual(t.feed([0xC0, 5]), [0, 0, 5])
        XCTAssertNil(t.feed([0xB0, 0, 2]))
        XCTAssertNil(t.feed([0xB0, 32, 3]))
        XCTAssertEqual(t.feed([0xC0, 10]), [0, 259, 10])
        XCTAssertEqual(t.feed([0xC0, 0x8B]), [0, 259, 11])
        XCTAssertNil(t.feed([0xB0, 0, 1]))
        XCTAssertEqual(t.feed([0xC0, 1]), [0, 131, 1])
    }

    func testChannelsAndJunk() {
        var t = BankProgram()
        XCTAssertNil(t.feed([0xB3, 0, 1]))
        XCTAssertEqual(t.feed([0xC3, 7]), [3, 128, 7])
        XCTAssertEqual(t.feed([0xC0, 7]), [0, 0, 7])
        XCTAssertNil(t.feed([]))
        XCTAssertNil(t.feed([0xC0]))
        XCTAssertNil(t.feed([0xB0, 0]))
        XCTAssertNil(t.feed([0x90, 60, 100]))
        XCTAssertNil(t.feed([0xB0, 7, 100]))
    }
}
