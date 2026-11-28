import XCTest
@testable import LightEngine

final class SelectionStepTests: XCTestCase {
    func testStep() {
        XCTAssertNil(SelectionStep.step(count: 0, current: nil, forward: true))
        XCTAssertEqual(SelectionStep.step(count: 3, current: nil, forward: true), 0)
        XCTAssertEqual(SelectionStep.step(count: 3, current: nil, forward: false), 2)
        XCTAssertEqual(SelectionStep.step(count: 3, current: 2, forward: true), 0)
        XCTAssertEqual(SelectionStep.step(count: 3, current: 0, forward: false), 2)
        XCTAssertEqual(SelectionStep.step(count: 3, current: 1, forward: true), 2)
    }

    func testActive() {
        XCTAssertEqual(SelectionStep.active(ids: ["a", "b"], current: nil), ["a", "b"])
        XCTAssertEqual(SelectionStep.active(ids: ["a", "b"], current: 1), ["b"])
        XCTAssertEqual(SelectionStep.active(ids: ["a", "b"], current: 5), [])
    }
}
