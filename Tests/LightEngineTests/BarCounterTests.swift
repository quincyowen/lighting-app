import XCTest
@testable import LightEngine

final class BarCounterTests: XCTestCase {
    func testPosition() {
        XCTAssertEqual(BarCounter.position(beat: 9, beatsPerBar: 4, barsPerPhrase: 8), [3, 2, 1])
        XCTAssertEqual(BarCounter.position(beat: 32, beatsPerBar: 4, barsPerPhrase: 8), [9, 1, 2])
        XCTAssertEqual(BarCounter.position(beat: 5, beatsPerBar: 0, barsPerPhrase: 0), [6, 1, 6])
        XCTAssertEqual(BarCounter.position(beat: -1, beatsPerBar: 4, barsPerPhrase: 8), [0, 0, 0])
    }

    func testTextAndPhrase() {
        XCTAssertEqual(BarCounter.text(beat: 9, beatsPerBar: 4, barsPerPhrase: 8), "Bar 3 · 2/4")
        XCTAssertEqual(BarCounter.text(beat: 5, beatsPerBar: 3, barsPerPhrase: 4), "Bar 2 · 3/3")
        XCTAssertEqual(BarCounter.text(beat: -3, beatsPerBar: 4, barsPerPhrase: 8), "--")
        XCTAssertTrue(BarCounter.isPhraseStart(beat: 32, beatsPerBar: 4, barsPerPhrase: 8))
        XCTAssertTrue(BarCounter.isPhraseStart(beat: 0, beatsPerBar: 4, barsPerPhrase: 8))
        XCTAssertFalse(BarCounter.isPhraseStart(beat: 33, beatsPerBar: 4, barsPerPhrase: 8))
        XCTAssertFalse(BarCounter.isPhraseStart(beat: -32, beatsPerBar: 4, barsPerPhrase: 8))
    }
}
