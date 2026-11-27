import XCTest
@testable import LightEngine

final class NDISourceListTests: XCTestCase {
    func testLifecycle() {
        var list = NDISourceList(timeout: 5)
        list.update(discovered: ["B (Wirecast)", "A (ProPresenter)"], at: 0)
        XCTAssertEqual(list.available(at: 3), ["A (ProPresenter)", "B (Wirecast)"])
        list.update(discovered: ["A (ProPresenter)"], at: 4)
        XCTAssertTrue(list.isAvailable("B (Wirecast)", at: 5))
        XCTAssertFalse(list.isAvailable("B (Wirecast)", at: 6))
        XCTAssertFalse(list.isAvailable("C", at: 0))
        XCTAssertEqual(list.available(at: 6), ["A (ProPresenter)"])
        list.prune(at: 6)
        XCTAssertEqual(list.lastSeen, ["A (ProPresenter)": 4])
    }
}
