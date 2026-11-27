import XCTest
@testable import LightEngine

final class PhaserStepsTests: XCTestCase {
    func testHardSteps() {
        let s: [Double] = [0, 1]
        XCTAssertEqual(PhaserSteps.value(steps: s, position: 0, transition: 0), 0)
        XCTAssertEqual(PhaserSteps.value(steps: s, position: 0.25, transition: 0), 0)
        XCTAssertEqual(PhaserSteps.value(steps: s, position: 0.5, transition: 0), 1)
        XCTAssertEqual(PhaserSteps.value(steps: s, position: 0.75, transition: 0), 1)
        XCTAssertEqual(PhaserSteps.value(steps: s, position: 1.0, transition: 0), 0)
        XCTAssertEqual(PhaserSteps.value(steps: s, position: -0.25, transition: 0), 1)
        XCTAssertEqual(PhaserSteps.value(steps: [0.2, 0.6, 1.0], position: 0.5, transition: 0), 0.6)
        XCTAssertEqual(PhaserSteps.value(steps: [], position: 0.5, transition: 0), 0)
    }

    func testTransitions() {
        let s: [Double] = [0, 1]
        XCTAssertEqual(PhaserSteps.value(steps: s, position: 0.25, transition: 1), 0.5)
        XCTAssertEqual(PhaserSteps.value(steps: s, position: 0.75, transition: 1), 0.5)
        XCTAssertEqual(PhaserSteps.value(steps: s, position: 0.125, transition: 0.5), 0)
        XCTAssertEqual(PhaserSteps.value(steps: s, position: 0.375, transition: 0.5), 0.5)
    }

    func testPosition() {
        XCTAssertEqual(PhaserSteps.position(index: 1, count: 4, spread: 1, time: 0, speed: 1), 0.25)
        XCTAssertEqual(PhaserSteps.position(index: 2, count: 4, spread: 1, time: 1.5, speed: 1), 0)
        XCTAssertEqual(PhaserSteps.position(index: 0, count: 0, spread: 1, time: 0.25, speed: 2), 0.5)
        XCTAssertEqual(PhaserSteps.position(index: 3, count: 4, spread: 0.5, time: 0, speed: 1), 0.375)
    }
}
