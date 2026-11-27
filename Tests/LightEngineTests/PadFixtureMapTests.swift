import XCTest
@testable import LightEngine

final class PadFixtureMapTests: XCTestCase {
    func testAssign() {
        let pos: [String: [Double]] = ["sp": [0.9, 0.9], "fw": [0.1, 0.1], "mh": [0.12, 0.2], "x": [0.5]]
        let map = PadFixtureMap.assign(positions: pos, cols: 2, rows: 2)
        XCTAssertEqual(map, ["fw", "", "", "sp"])
        XCTAssertEqual(PadFixtureMap.filledCount(map), 2)
    }

    func testRow() {
        XCTAssertEqual(PadFixtureMap.assign(positions: ["a": [0, 0.5], "b": [1, 0.5]], cols: 4, rows: 1), ["a", "", "", "b"])
        XCTAssertEqual(PadFixtureMap.assign(positions: [:], cols: 2, rows: 1), ["", ""])
    }
}
