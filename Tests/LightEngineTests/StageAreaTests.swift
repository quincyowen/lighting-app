import XCTest
@testable import LightEngine

final class StageAreaTests: XCTestCase {
    func testAreas() {
        XCTAssertEqual(StageArea.name(x: 0.1, y: 0.1), "DSR")
        XCTAssertEqual(StageArea.name(x: 0.5, y: 0.1), "DSC")
        XCTAssertEqual(StageArea.name(x: 0.9, y: 0.1), "DSL")
        XCTAssertEqual(StageArea.name(x: 0.1, y: 0.5), "SR")
        XCTAssertEqual(StageArea.name(x: 0.5, y: 0.5), "C")
        XCTAssertEqual(StageArea.name(x: 0.9, y: 0.5), "SL")
        XCTAssertEqual(StageArea.name(x: 0.5, y: 0.9), "USC")
        XCTAssertEqual(StageArea.name(x: -3, y: 7), "USR")
        XCTAssertEqual(StageArea.name(x: 1, y: 0), "DSL")
    }
}
