import XCTest
@testable import LightEngine

final class UniverseStatsTests: XCTestCase {
    func testStats() {
        let u: [UInt8] = [0, 0, 128, 0, 255, 7, 0]
        XCTAssertEqual(UniverseStats.activeCount(u), 3)
        XCTAssertEqual(UniverseStats.maxLevel(u), 255)
        XCTAssertEqual(UniverseStats.firstActive(u), 3)
        XCTAssertEqual(UniverseStats.lastActive(u), 6)
        XCTAssertEqual(UniverseStats.summary(u), "3 active, max 255, 3-6")
        XCTAssertEqual(UniverseStats.summary([0, 0]), "silent")
        XCTAssertEqual(UniverseStats.maxLevel([]), 0)
        XCTAssertNil(UniverseStats.firstActive([]))
    }
}
