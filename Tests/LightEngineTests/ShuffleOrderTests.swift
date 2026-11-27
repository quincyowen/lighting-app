import XCTest
@testable import LightEngine

final class ShuffleOrderTests: XCTestCase {
    func testKnownOrders() {
        XCTAssertEqual(ShuffleOrder.shuffled(["a", "b", "c", "d", "e"], seed: 42), ["a", "d", "b", "c", "e"])
        XCTAssertEqual(ShuffleOrder.shuffled(["a", "b", "c", "d", "e"], seed: 7), ["c", "b", "a", "e", "d"])
        XCTAssertEqual(ShuffleOrder.shuffled(["a", "b"], seed: 0), ["a", "b"])
    }

    func testProperties() {
        let ids = (1...12).map { "f\($0)" }
        let out = ShuffleOrder.shuffled(ids, seed: 99)
        XCTAssertEqual(out.sorted(), ids.sorted())
        XCTAssertEqual(ShuffleOrder.shuffled(ids, seed: 99), out)
        XCTAssertEqual(ShuffleOrder.shuffled([], seed: 3), [])
        XCTAssertEqual(ShuffleOrder.shuffled(["x"], seed: 3), ["x"])
    }
}
