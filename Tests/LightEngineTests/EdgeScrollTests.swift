import XCTest
@testable import LightEngine

final class EdgeScrollTests: XCTestCase {
    func testSpeed() {
        XCTAssertEqual(EdgeScroll.speed(position: 0, length: 400), -600, accuracy: 1e-9)
        XCTAssertEqual(EdgeScroll.speed(position: 20, length: 400), -300, accuracy: 1e-9)
        XCTAssertEqual(EdgeScroll.speed(position: 40, length: 400), 0, accuracy: 1e-9)
        XCTAssertEqual(EdgeScroll.speed(position: 200, length: 400), 0, accuracy: 1e-9)
        XCTAssertEqual(EdgeScroll.speed(position: 380, length: 400), 300, accuracy: 1e-9)
        XCTAssertEqual(EdgeScroll.speed(position: 450, length: 400), 600, accuracy: 1e-9)
        XCTAssertEqual(EdgeScroll.speed(position: -10, length: 400), -600, accuracy: 1e-9)
        XCTAssertEqual(EdgeScroll.speed(position: 10, length: 400, zone: 0), 0, accuracy: 1e-9)
        XCTAssertEqual(EdgeScroll.speed(position: 95, length: 100, zone: 10, maxSpeed: 100), 50, accuracy: 1e-9)
    }
}
