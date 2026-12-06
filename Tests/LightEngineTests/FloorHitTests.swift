import XCTest
@testable import LightEngine

final class FloorHitTests: XCTestCase {
    func testHits() {
        XCTAssertEqual(FloorHit.hit(originX: 0, originY: 5, originZ: 0, dirX: 0, dirY: -1, dirZ: 0), FloorPoint(x: 0, z: 0))
        XCTAssertEqual(FloorHit.hit(originX: 1, originY: 4, originZ: 2, dirX: 1, dirY: -2, dirZ: 0), FloorPoint(x: 3, z: 2))
        XCTAssertEqual(FloorHit.hit(originX: 0, originY: 3, originZ: 0, dirX: 0, dirY: -1, dirZ: 1), FloorPoint(x: 0, z: 3))
        XCTAssertEqual(FloorHit.hit(originX: 0, originY: 0, originZ: 0, dirX: 0, dirY: -1, dirZ: 0), FloorPoint(x: 0, z: 0))
    }

    func testMisses() {
        XCTAssertNil(FloorHit.hit(originX: 0, originY: 5, originZ: 0, dirX: 1, dirY: 0, dirZ: 0))
        XCTAssertNil(FloorHit.hit(originX: 0, originY: 5, originZ: 0, dirX: 0, dirY: 1, dirZ: 0))
        XCTAssertNil(FloorHit.hit(originX: 0, originY: -1, originZ: 0, dirX: 0, dirY: -1, dirZ: 0))
    }
}
