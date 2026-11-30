import XCTest
@testable import LightEngine

final class BeamHeightTests: XCTestCase {
    func testHeight() {
        XCTAssertEqual(BeamHeight.height(at: 20, fixtureHeight: 6, downAngle: 10), 2.4734603858307005, accuracy: 1e-9)
        XCTAssertEqual(BeamHeight.height(at: 10, fixtureHeight: 6, downAngle: 45), -4, accuracy: 1e-9)
        XCTAssertEqual(BeamHeight.height(at: 10, fixtureHeight: 6, downAngle: 0), 6, accuracy: 1e-9)
        XCTAssertEqual(BeamHeight.height(at: 10, fixtureHeight: 6, downAngle: -45), 16, accuracy: 1e-9)
    }

    func testCrossesEyes() {
        XCTAssertTrue(BeamHeight.crossesEyes(fixtureHeight: 6, downAngle: 10, from: 15, to: 25, eyeMin: 1.1, eyeMax: 1.8))
        XCTAssertFalse(BeamHeight.crossesEyes(fixtureHeight: 6, downAngle: 10, from: 5, to: 15, eyeMin: 1.1, eyeMax: 1.8))
        XCTAssertFalse(BeamHeight.crossesEyes(fixtureHeight: 6, downAngle: 0, from: 5, to: 30, eyeMin: 1.1, eyeMax: 1.8))
        XCTAssertTrue(BeamHeight.crossesEyes(fixtureHeight: 6, downAngle: 10, from: 30, to: 15, eyeMin: 1.1, eyeMax: 1.8))
    }
}
