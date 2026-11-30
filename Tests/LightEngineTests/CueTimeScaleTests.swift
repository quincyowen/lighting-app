import XCTest
@testable import LightEngine

final class CueTimeScaleTests: XCTestCase {
    func testScale() {
        XCTAssertEqual(CueTimeScale.scale([2, 3.3, 0], factor: 0.5), [1, 1.7, 0])
        XCTAssertEqual(CueTimeScale.scale([2, 3], factor: -1), [0, 0])
    }

    func testEdit() {
        XCTAssertEqual(CueTimeScale.edit([2, 5], text: "*0.5"), [1, 2.5])
        XCTAssertEqual(CueTimeScale.edit([2, 5], text: "/ 4"), [0.5, 1.3])
        XCTAssertEqual(CueTimeScale.edit([2, 5], text: "+1"), [3, 6])
        XCTAssertEqual(CueTimeScale.edit([2, 0.3], text: "-0.5"), [1.5, 0])
        XCTAssertEqual(CueTimeScale.edit([2, 5], text: " 3 "), [3, 3])
        XCTAssertNil(CueTimeScale.edit([2], text: "/0"))
        XCTAssertNil(CueTimeScale.edit([2], text: "*x"))
        XCTAssertNil(CueTimeScale.edit([2], text: ""))
        XCTAssertNil(CueTimeScale.edit([2], text: "fast"))
    }
}
