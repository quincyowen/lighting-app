import XCTest
@testable import LightEngine

final class SignalBarsTests: XCTestCase {
    func testBars() {
        XCTAssertEqual(SignalBars.bars(percent: 0), 0)
        XCTAssertEqual(SignalBars.bars(percent: 1), 1)
        XCTAssertEqual(SignalBars.bars(percent: 25), 1)
        XCTAssertEqual(SignalBars.bars(percent: 26), 2)
        XCTAssertEqual(SignalBars.bars(percent: 75), 3)
        XCTAssertEqual(SignalBars.bars(percent: 76), 4)
        XCTAssertEqual(SignalBars.bars(percent: 150), 4)
        XCTAssertEqual(SignalBars.bars(percent: -3), 0)
    }

    func testGlyph() {
        XCTAssertEqual(SignalBars.glyph(bars: 3), "▮▮▮▯")
        XCTAssertEqual(SignalBars.glyph(bars: 0), "▯▯▯▯")
        XCTAssertEqual(SignalBars.glyph(bars: 9), "▮▮▮▮")
    }
}
