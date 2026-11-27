import XCTest
@testable import LightEngine

final class SelectionToolsTests: XCTestCase {
    func testTypeAhead() {
        let ids = ["w1", "w2", "s1"]
        let names = ["Wash 1", "Wash 2", "Spot 1"]
        XCTAssertEqual(SelectionTools.typeAhead("wa", ids: ids, shortNames: names), "w1")
        XCTAssertEqual(SelectionTools.typeAhead("SP", ids: ids, shortNames: names), "s1")
        XCTAssertNil(SelectionTools.typeAhead("x", ids: ids, shortNames: names))
        XCTAssertNil(SelectionTools.typeAhead("", ids: ids, shortNames: names))
    }

    func testAllOfType() {
        XCTAssertEqual(SelectionTools.allOfType("wash", fixtureTypes: ["w2": "wash", "w1": "wash", "s1": "spot"]), ["w1", "w2"])
        XCTAssertEqual(SelectionTools.allOfType("par", fixtureTypes: ["w1": "wash"]), [])
    }

    func testNearest() {
        let pos: [String: [Double]] = ["a": [0, 0], "b": [1, 0], "c": [2, 0], "d": [1, 1], "e": [0, -3], "f": [-1, 1]]
        XCTAssertEqual(SelectionTools.nearest(from: "a", direction: .right, positions: pos), "b")
        XCTAssertEqual(SelectionTools.nearest(from: "c", direction: .left, positions: pos), "b")
        XCTAssertEqual(SelectionTools.nearest(from: "a", direction: .down, positions: pos), "d")
        XCTAssertEqual(SelectionTools.nearest(from: "a", direction: .up, positions: pos), "e")
        XCTAssertEqual(SelectionTools.nearest(from: "a", direction: .left, positions: pos), "f")
        XCTAssertNil(SelectionTools.nearest(from: "e", direction: .up, positions: pos))
        XCTAssertNil(SelectionTools.nearest(from: "zz", direction: .up, positions: pos))
    }
}
