import XCTest
@testable import LightEngine

final class UniverseUsageTests: XCTestCase {
    func testUsage() {
        let patches = [[1, 1, 10], [1, 5, 10], [2, 510, 6], [3, 1, 0], [4, 7]]
        XCTAssertEqual(UniverseUsage.used(patches), [1: 14, 2: 3])
        XCTAssertEqual(UniverseUsage.free(patches, universe: 1), 498)
        XCTAssertEqual(UniverseUsage.free(patches, universe: 4), 512)
        XCTAssertEqual(UniverseUsage.used([]), [:])
    }
}
