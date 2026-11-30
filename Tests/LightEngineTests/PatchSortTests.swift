import XCTest
@testable import LightEngine

final class PatchSortTests: XCTestCase {
    private let rows = [
        PatchRow(id: 3, name: "wash 2", universe: 1, address: 40, type: "Wash"),
        PatchRow(id: 1, name: "Spot 1", universe: 2, address: 1, type: "spot"),
        PatchRow(id: 2, name: "Wash 1", universe: 1, address: 300, type: "Wash"),
        PatchRow(id: 4, name: "Spot 1", universe: 1, address: 300, type: "Spot"),
    ]

    func testColumns() {
        XCTAssertEqual(PatchSort.sorted(rows, by: "id", ascending: true).map(\.id), [1, 2, 3, 4])
        XCTAssertEqual(PatchSort.sorted(rows, by: "Name", ascending: true).map(\.id), [1, 4, 2, 3])
        XCTAssertEqual(PatchSort.sorted(rows, by: "address", ascending: true).map(\.id), [3, 2, 4, 1])
        XCTAssertEqual(PatchSort.sorted(rows, by: "type", ascending: true).map(\.id), [1, 4, 2, 3])
    }

    func testDescendingKeepsIdTiebreak() {
        XCTAssertEqual(PatchSort.sorted(rows, by: "type", ascending: false).map(\.id), [2, 3, 1, 4])
        XCTAssertEqual(PatchSort.sorted(rows, by: "address", ascending: false).map(\.id), [1, 2, 4, 3])
        XCTAssertEqual(PatchSort.sorted(rows, by: "bogus", ascending: false).map(\.id), [4, 3, 2, 1])
    }
}
