import XCTest
@testable import LightEngine

final class UniverseRemapTests: XCTestCase {
    func testApplyAndCollisions() {
        XCTAssertEqual(UniverseRemap.apply(1, map: [1: 5]), 5)
        XCTAssertEqual(UniverseRemap.apply(2, map: [1: 5]), 2)
        XCTAssertEqual(UniverseRemap.collisions(sources: [1, 2, 3, 3], map: [1: 5, 2: 3]), [3])
        XCTAssertEqual(UniverseRemap.collisions(sources: [1, 2], map: [1: 2, 2: 1]), [])
        XCTAssertEqual(UniverseRemap.collisions(sources: [1, 2, 3, 4], map: [1: 9, 2: 9, 3: 4]), [4, 9])
    }

    func testInvalid() {
        XCTAssertEqual(UniverseRemap.invalid([1: 0, 2: 64000, 3: 7, 4: 63999]), [1, 2])
    }
}
