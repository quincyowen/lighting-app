import XCTest
@testable import LightEngine

final class FaderBankTests: XCTestCase {
    func testBanks() {
        XCTAssertEqual(FaderBank.bankCount(total: 20, size: 8), 3)
        XCTAssertEqual(FaderBank.bankCount(total: 0, size: 8), 1)
        XCTAssertEqual(FaderBank.bankCount(total: 5, size: 0), 0)
        XCTAssertEqual(FaderBank.playbackIndex(fader: 2, bank: 1, size: 8, total: 20), 10)
        XCTAssertNil(FaderBank.playbackIndex(fader: 7, bank: 2, size: 8, total: 20))
        XCTAssertNil(FaderBank.playbackIndex(fader: 8, bank: 0, size: 8, total: 20))
    }

    func testLabel() {
        XCTAssertEqual(FaderBank.label(bank: 0, size: 8, total: 20), "1-8")
        XCTAssertEqual(FaderBank.label(bank: 2, size: 8, total: 20), "17-20")
        XCTAssertEqual(FaderBank.label(bank: 3, size: 8, total: 20), "")
    }
}
