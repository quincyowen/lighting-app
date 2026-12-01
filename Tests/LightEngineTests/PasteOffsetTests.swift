import XCTest
@testable import LightEngine

final class PasteOffsetTests: XCTestCase {
    func testOffset() {
        XCTAssertEqual(PasteOffset.offset(paste: 1, step: [0.5, 0.25]), [0.5, 0.25])
        XCTAssertEqual(PasteOffset.offset(paste: 3, step: [0.5, 0.25]), [1.5, 0.75])
        XCTAssertEqual(PasteOffset.offset(paste: 0, step: [0.5, 0.25]), [0, 0])
        XCTAssertEqual(PasteOffset.offset(paste: 2, step: [1]), [2, 0])
    }

    func testPosition() {
        XCTAssertEqual(PasteOffset.position([1, 1], paste: 2, step: [0.5, 0.5], stage: [10, 5]), [2, 2])
        XCTAssertEqual(PasteOffset.position([9, 1], paste: 3, step: [0.5, 0.5], stage: [10, 5]), [9, 1])
        XCTAssertEqual(PasteOffset.position([1, 1], paste: 1, step: [-2, 0], stage: [10, 5]), [1, 1])
        XCTAssertEqual(PasteOffset.position([1], paste: 1, step: [1, 1], stage: [10, 5]), [1])
    }
}
