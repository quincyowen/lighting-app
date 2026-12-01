import XCTest
@testable import LightEngine

final class PixelLineTests: XCTestCase {
    private func xy(_ cells: [PixelCell]) -> [[Int]] { cells.map { [$0.x, $0.y] } }

    func testCells() {
        XCTAssertEqual(xy(PixelLine.cells(from: PixelCell(x: 0, y: 0), to: PixelCell(x: 4, y: 2))), [[0, 0], [1, 1], [2, 1], [3, 2], [4, 2]])
        XCTAssertEqual(xy(PixelLine.cells(from: PixelCell(x: 3, y: 3), to: PixelCell(x: 3, y: 3))), [[3, 3]])
        XCTAssertEqual(xy(PixelLine.cells(from: PixelCell(x: 2, y: 5), to: PixelCell(x: 0, y: 0))), [[2, 5], [2, 4], [1, 3], [1, 2], [0, 1], [0, 0]])
        XCTAssertEqual(xy(PixelLine.cells(from: PixelCell(x: 0, y: 0), to: PixelCell(x: 3, y: -3))), [[0, 0], [1, -1], [2, -2], [3, -3]])
    }

    func testClipped() {
        XCTAssertEqual(xy(PixelLine.clipped(from: PixelCell(x: -2, y: 1), to: PixelCell(x: 2, y: 1), width: 2, height: 2)), [[0, 1], [1, 1]])
        XCTAssertEqual(PixelLine.clipped(from: PixelCell(x: 5, y: 5), to: PixelCell(x: 6, y: 6), width: 2, height: 2), [])
    }
}
