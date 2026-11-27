import XCTest
@testable import LightEngine

final class PadLayerMergeTests: XCTestCase {
    func testHTP() {
        XCTAssertEqual(PadLayerMerge.merge(base: [0.2, 0.8, 0.5], pad: [1, 0.5, 0], master: 0.5, mode: .htp), [0.5, 0.8, 0.5])
        XCTAssertEqual(PadLayerMerge.merge(base: [0, 0], pad: [0.7], master: 1.5, mode: .htp), [0.7, 0])
        XCTAssertEqual(PadLayerMerge.merge(base: [1.4, 0.3], pad: [0, 0], master: 1, mode: .htp), [1, 0.3])
    }

    func testLTP() {
        XCTAssertEqual(PadLayerMerge.merge(base: [0.2, 0.8, 0.5], pad: [1, 0.5, 0], master: 0.5, mode: .ltp), [0.5, 0.25, 0.5])
        XCTAssertEqual(PadLayerMerge.merge(base: [0.6], pad: [1], master: 0, mode: .ltp), [0])
        XCTAssertEqual(PadLayerMerge.merge(base: [0.6, 0.4], pad: [], master: 1, mode: .ltp), [0.6, 0.4])
    }
}