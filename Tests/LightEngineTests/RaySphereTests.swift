import XCTest
@testable import LightEngine

final class RaySphereTests: XCTestCase {
    func testHits() {
        XCTAssertEqual(RaySphere.hit(origin: [0, 0, 10], direction: [0, 0, -2], center: [0, 0, 0], radius: 1) ?? -1, 9, accuracy: 1e-9)
        XCTAssertEqual(RaySphere.hit(origin: [0, 0, 0], direction: [1, 0, 0], center: [0, 0, 0], radius: 1) ?? -1, 1, accuracy: 1e-9)
        XCTAssertEqual(RaySphere.hit(origin: [0, 0.6, 10], direction: [0, 0, -1], center: [0, 0, 0], radius: 1) ?? -1, 9.2, accuracy: 1e-9)
    }

    func testMisses() {
        XCTAssertNil(RaySphere.hit(origin: [0, 0, 10], direction: [0, 0, 1], center: [0, 0, 0], radius: 1))
        XCTAssertNil(RaySphere.hit(origin: [0, 0, 10], direction: [0, 0, -1], center: [5, 0, 0], radius: 1))
        XCTAssertNil(RaySphere.hit(origin: [0, 0, 10], direction: [0, 0, 0], center: [0, 0, 0], radius: 1))
        XCTAssertNil(RaySphere.hit(origin: [0, 0, 10], direction: [0, 0, -1], center: [0, 0, 0], radius: 0))
        XCTAssertNil(RaySphere.hit(origin: [0, 10], direction: [0, 0, -1], center: [0, 0, 0], radius: 1))
    }
}
