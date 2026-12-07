import XCTest
@testable import LightEngine

final class BoxSelectionApplyTests: XCTestCase {
    let ids = ["A", "B", "C", "D"]
    let screen: [ScreenPos?] = [ScreenPos(x: 10, y: 10, depth: 5), ScreenPos(x: 20, y: 20, depth: 5), nil, ScreenPos(x: 90, y: 90, depth: 5)]

    func testReplaceAndAdd() {
        XCTAssertEqual(BoxSelectionApply.apply(ids: ids, screen: screen, x0: 0, y0: 0, x1: 30, y1: 30, current: ["D"], mode: .replace), ["A", "B"])
        XCTAssertEqual(BoxSelectionApply.apply(ids: ids, screen: screen, x0: 30, y0: 30, x1: 0, y1: 0, current: ["D", "B"], mode: .add), ["D", "B", "A"])
        XCTAssertEqual(BoxSelectionApply.apply(ids: ids, screen: screen, x0: 5, y0: 5, x1: 6, y1: 6, current: ["D"], mode: .replace), [])
    }

    func testToggleAndSubtract() {
        XCTAssertEqual(BoxSelectionApply.apply(ids: ids, screen: screen, x0: 0, y0: 0, x1: 30, y1: 30, current: ["B", "D"], mode: .toggle), ["D", "A"])
        XCTAssertEqual(BoxSelectionApply.apply(ids: ids, screen: screen, x0: 0, y0: 0, x1: 100, y1: 100, current: ["B", "C", "D"], mode: .subtract), ["C"])
    }

    func testIdsShorterThanScreen() {
        XCTAssertEqual(BoxSelectionApply.apply(ids: ["A"], screen: screen, x0: 0, y0: 0, x1: 100, y1: 100, current: [], mode: .replace), ["A"])
        XCTAssertEqual(BoxSelectionApply.apply(ids: ["A", "A"], screen: screen, x0: 0, y0: 0, x1: 100, y1: 100, current: [], mode: .replace), ["A"])
    }
}
