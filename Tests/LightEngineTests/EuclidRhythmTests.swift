import XCTest
@testable import LightEngine

final class EuclidRhythmTests: XCTestCase {
    func testPatterns() {
        XCTAssertEqual(EuclidRhythm.text(EuclidRhythm.pattern(hits: 3, steps: 8, rotate: 0)), "x..x..x.")
        XCTAssertEqual(EuclidRhythm.text(EuclidRhythm.pattern(hits: 3, steps: 8, rotate: 1)), ".x..x..x")
        XCTAssertEqual(EuclidRhythm.text(EuclidRhythm.pattern(hits: 3, steps: 8, rotate: -1)), "..x..x.x")
        XCTAssertEqual(EuclidRhythm.text(EuclidRhythm.pattern(hits: 5, steps: 8, rotate: 0)), "x.x.xx.x")
        XCTAssertEqual(EuclidRhythm.text(EuclidRhythm.pattern(hits: 4, steps: 4, rotate: 0)), "xxxx")
        XCTAssertEqual(EuclidRhythm.text(EuclidRhythm.pattern(hits: 0, steps: 5, rotate: 0)), ".....")
        XCTAssertEqual(EuclidRhythm.text(EuclidRhythm.pattern(hits: 9, steps: 4, rotate: 0)), "xxxx")
        XCTAssertEqual(EuclidRhythm.text(EuclidRhythm.pattern(hits: 2, steps: 5, rotate: 7)), "x.x..")
        XCTAssertEqual(EuclidRhythm.pattern(hits: 3, steps: 0, rotate: 0), [])
        XCTAssertEqual(EuclidRhythm.text([]), "")
    }
}
