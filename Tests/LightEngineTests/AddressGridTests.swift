import XCTest
@testable import LightEngine

final class AddressGridTests: XCTestCase {
    func testCell() {
        XCTAssertEqual(AddressGrid.cell(address: 1)?.row, 0)
        XCTAssertEqual(AddressGrid.cell(address: 1)?.column, 0)
        XCTAssertEqual(AddressGrid.cell(address: 33)?.row, 1)
        XCTAssertEqual(AddressGrid.cell(address: 512)?.column, 31)
        XCTAssertEqual(AddressGrid.cell(address: 512)?.row, 15)
        XCTAssertEqual(AddressGrid.cell(address: 20, columns: 16)?.column, 3)
        XCTAssertNil(AddressGrid.cell(address: 513))
        XCTAssertNil(AddressGrid.cell(address: 5, columns: 0))
    }

    func testAddressAndCells() {
        XCTAssertEqual(AddressGrid.address(row: 1, column: 0), 33)
        XCTAssertEqual(AddressGrid.address(row: 15, column: 31), 512)
        XCTAssertNil(AddressGrid.address(row: 16, column: 0))
        XCTAssertNil(AddressGrid.address(row: 0, column: 32))
        XCTAssertEqual(AddressGrid.cells(address: 31, footprint: 4), [[0, 30], [0, 31], [1, 0], [1, 1]])
        XCTAssertEqual(AddressGrid.cells(address: 511, footprint: 4), [[15, 30], [15, 31]])
        XCTAssertEqual(AddressGrid.cells(address: 1, footprint: 0), [])
    }
}
