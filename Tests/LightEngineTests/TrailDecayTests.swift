import XCTest
@testable import LightEngine

final class TrailDecayTests: XCTestCase {
    func testFactor() {
        XCTAssertEqual(TrailDecay.factor(dt: 1, halfLife: 1), 0.5)
        XCTAssertEqual(TrailDecay.factor(dt: 2, halfLife: 1), 0.25)
        XCTAssertEqual(TrailDecay.factor(dt: 0.5, halfLife: 0.5), 0.5)
        XCTAssertEqual(TrailDecay.factor(dt: 0, halfLife: 1), 1)
        XCTAssertEqual(TrailDecay.factor(dt: 1, halfLife: 0), 0)
        XCTAssertEqual(TrailDecay.factor(dt: 0, halfLife: 0), 0)
    }

    func testDecay() {
        XCTAssertEqual(TrailDecay.decay([1, 0.5, 0.0015], dt: 1, halfLife: 1), [0.5, 0.25, 0])
        XCTAssertEqual(TrailDecay.decay([], dt: 1, halfLife: 1), [])
    }

    func testAddStroke() {
        XCTAssertEqual(TrailDecay.addStroke([0.2, 0.9, 0.4], [0.5, 0.1]), [0.5, 0.9, 0.4])
        XCTAssertEqual(TrailDecay.addStroke([0, 0], [1, 1, 1]), [1, 1])
    }
}