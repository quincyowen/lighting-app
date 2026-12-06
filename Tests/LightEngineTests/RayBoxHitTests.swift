import XCTest
@testable import LightEngine

final class RayBoxHitTests: XCTestCase {
    let lo = [-1.0, -1, -1], hi = [1.0, 1, 1]

    func testHits() {
        XCTAssertEqual(RayBoxHit.hit(origin: [0, 0, 10], direction: [0, 0, -1], boxMin: lo, boxMax: hi) ?? -1, 9, accuracy: 1e-9)
        XCTAssertEqual(RayBoxHit.hit(origin: [0, 0, 10], direction: [0, 0, -2], boxMin: lo, boxMax: hi) ?? -1, 4.5, accuracy: 1e-9)
        XCTAssertEqual(RayBoxHit.hit(origin: [0, 0, 0], direction: [1, 1, 0], boxMin: lo, boxMax: hi) ?? -1, 0, accuracy: 1e-9)
        XCTAssertEqual(RayBoxHit.hit(origin: [-5, -5, 0], direction: [1, 1, 0], boxMin: lo, boxMax: hi) ?? -1, 4, accuracy: 1e-9)
    }

    func testMisses() {
        XCTAssertNil(RayBoxHit.hit(origin: [5, 0, 10], direction: [0, 0, -1], boxMin: lo, boxMax: hi))
        XCTAssertNil(RayBoxHit.hit(origin: [0, 0, 10], direction: [0, 0, 1], boxMin: lo, boxMax: hi))
        XCTAssertNil(RayBoxHit.hit(origin: [-5, 3, 0], direction: [1, 1, 0], boxMin: lo, boxMax: hi))
        XCTAssertNil(RayBoxHit.hit(origin: [0, 0, 10], direction: [0, 0, 0], boxMin: lo, boxMax: hi))
        XCTAssertNil(RayBoxHit.hit(origin: [0, 0], direction: [0, 0, -1], boxMin: lo, boxMax: hi))
    }
}
