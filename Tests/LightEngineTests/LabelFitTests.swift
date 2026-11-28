import XCTest
@testable import LightEngine

final class LabelFitTests: XCTestCase {
    func testFontSize() {
        XCTAssertEqual(LabelFit.fontSize(characters: 10, width: 120, maxSize: 18, minSize: 9), 18)
        XCTAssertEqual(LabelFit.fontSize(characters: 20, width: 120, maxSize: 18, minSize: 9), 10)
        XCTAssertEqual(LabelFit.fontSize(characters: 40, width: 120, maxSize: 18, minSize: 9), 9)
        XCTAssertEqual(LabelFit.fontSize(characters: 0, width: 120, maxSize: 18, minSize: 9), 18)
    }

    func testLines() {
        XCTAssertEqual(LabelFit.lines(characters: 10, width: 120, size: 10), 1)
        XCTAssertEqual(LabelFit.lines(characters: 45, width: 120, size: 10), 3)
        XCTAssertEqual(LabelFit.lines(characters: 0, width: 120, size: 10), 1)
        XCTAssertEqual(LabelFit.lines(characters: 5, width: 1, size: 10), 5)
    }
}
