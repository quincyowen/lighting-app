import XCTest
@testable import LightEngine

final class StepValueTests: XCTestCase {
    func testStep() {
        XCTAssertEqual(StepValue.step(0.9, by: 0.2, min: 0, max: 1, wrap: false), 1)
        XCTAssertEqual(StepValue.step(0.9, by: 0.2, min: 0, max: 1, wrap: true), 0.1, accuracy: 1e-9)
        XCTAssertEqual(StepValue.step(10, by: -30, min: 0, max: 360, wrap: true), 340, accuracy: 1e-9)
        XCTAssertEqual(StepValue.step(350, by: 10, min: 0, max: 360, wrap: true), 0, accuracy: 1e-9)
        XCTAssertEqual(StepValue.step(-170, by: -20, min: -180, max: 180, wrap: true), 170, accuracy: 1e-9)
        XCTAssertEqual(StepValue.step(0, by: -1, min: 0, max: 1, wrap: false), 0)
        XCTAssertEqual(StepValue.step(5, by: 1, min: 3, max: 3, wrap: true), 3)
    }
}
