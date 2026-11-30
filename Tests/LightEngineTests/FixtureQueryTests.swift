import XCTest
@testable import LightEngine

final class FixtureQueryTests: XCTestCase {
    private let rows = [
        FixtureRow(id: 101, name: "Spot SL", type: "Rogue R2X Spot", universe: 1),
        FixtureRow(id: 102, name: "Spot SR", type: "Rogue R2X Spot", universe: 1),
        FixtureRow(id: 201, name: "Wash 1", type: "Fuze Wash", universe: 2),
        FixtureRow(id: 5, name: "Hazer", type: "Hazebase", universe: 2),
    ]

    func testForms() {
        XCTAssertEqual(FixtureQuery.filter(rows, query: "u:2"), [201, 5])
        XCTAssertEqual(FixtureQuery.filter(rows, query: "type:wash"), [201])
        XCTAssertEqual(FixtureQuery.filter(rows, query: "110-100"), [101, 102])
        XCTAssertEqual(FixtureQuery.filter(rows, query: "5"), [5])
        XCTAssertEqual(FixtureQuery.filter(rows, query: "haze"), [5])
    }

    func testCombined() {
        XCTAssertEqual(FixtureQuery.filter(rows, query: "spot  u:1 sr"), [102])
        XCTAssertEqual(FixtureQuery.filter(rows, query: "U:x"), [])
        XCTAssertEqual(FixtureQuery.filter(rows, query: "  "), [101, 102, 201, 5])
        XCTAssertEqual(FixtureQuery.filter(rows, query: "r2x"), [101, 102])
    }
}
