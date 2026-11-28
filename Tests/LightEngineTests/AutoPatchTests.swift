import XCTest
@testable import LightEngine

final class AutoPatchTests: XCTestCase {
    func testAddresses() {
        XCTAssertEqual(AutoPatch.addresses(count: 3, footprint: 10, universe: 1, address: 1, gap: 0), [[1, 1], [1, 11], [1, 21]])
        XCTAssertEqual(AutoPatch.addresses(count: 2, footprint: 10, universe: 1, address: 500, gap: 0), [[1, 500], [2, 1]])
        XCTAssertEqual(AutoPatch.addresses(count: 2, footprint: 4, universe: 1, address: 1, gap: 2), [[1, 1], [1, 7]])
        XCTAssertEqual(AutoPatch.addresses(count: 1, footprint: 600, universe: 1, address: 1, gap: 0), [])
        XCTAssertEqual(AutoPatch.addresses(count: 0, footprint: 4, universe: 1, address: 1, gap: 0), [])
    }
}
