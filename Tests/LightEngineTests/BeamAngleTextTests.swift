import XCTest
@testable import LightEngine

final class BeamAngleTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(BeamAngleText.text(minAngle: 25, maxAngle: nil), "25°")
        XCTAssertEqual(BeamAngleText.text(minAngle: 35, maxAngle: 12), "12°–35°")
        XCTAssertEqual(BeamAngleText.text(minAngle: 4.5, maxAngle: 45), "4.5°–45°")
        XCTAssertEqual(BeamAngleText.text(minAngle: 10, maxAngle: 10), "10°")
        XCTAssertEqual(BeamAngleText.text(minAngle: 0, maxAngle: nil), "--")
        XCTAssertEqual(BeamAngleText.text(minAngle: 10, maxAngle: -5), "--")
    }
}
