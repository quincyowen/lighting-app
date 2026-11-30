import XCTest
@testable import LightEngine

final class InputScaleTests: XCTestCase {
    func testNormalized() {
        let midi = InputScale(low: 0, high: 127)
        XCTAssertEqual(midi.normalized(63.5), 0.5, accuracy: 1e-12)
        XCTAssertEqual(midi.normalized(200), 1, accuracy: 1e-12)
        XCTAssertEqual(InputScale(low: 0, high: 127, invert: true).normalized(127), 0, accuracy: 1e-12)
        XCTAssertEqual(InputScale(low: 0, high: 127, exponent: 2).normalized(63.5), 0.25, accuracy: 1e-12)
        XCTAssertEqual(InputScale(low: 1, high: 0).normalized(0.25), 0.75, accuracy: 1e-12)
        XCTAssertEqual(InputScale(low: 5, high: 5).normalized(5), 0, accuracy: 1e-12)
    }

    func testRaw() {
        XCTAssertEqual(InputScale(low: 0, high: 127, exponent: 2).raw(0.25), 63.5, accuracy: 1e-9)
        XCTAssertEqual(InputScale(low: 0, high: 127, invert: true).raw(1), 0, accuracy: 1e-12)
        XCTAssertEqual(InputScale().raw(-3), 0, accuracy: 1e-12)
        XCTAssertEqual(InputScale(low: -1, high: 1).raw(0.75), 0.5, accuracy: 1e-12)
    }
}
