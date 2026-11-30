import XCTest
@testable import LightEngine

final class BeamFootprintTests: XCTestCase {
    func testDiameter() {
        XCTAssertEqual(BeamFootprint.diameter(throwDistance: 10, beamAngle: 90), 20, accuracy: 1e-9)
        XCTAssertEqual(BeamFootprint.diameter(throwDistance: 10, beamAngle: 60), 11.547005383792516, accuracy: 1e-9)
        XCTAssertEqual(BeamFootprint.diameter(throwDistance: 0, beamAngle: 60), 0, accuracy: 1e-12)
        XCTAssertEqual(BeamFootprint.diameter(throwDistance: 5, beamAngle: 180), 0, accuracy: 1e-12)
    }

    func testInverse() {
        XCTAssertEqual(BeamFootprint.throwDistance(forDiameter: 20, beamAngle: 90)!, 10, accuracy: 1e-9)
        XCTAssertEqual(BeamFootprint.beamAngle(diameter: 20, throwDistance: 10)!, 90, accuracy: 1e-9)
        XCTAssertEqual(BeamFootprint.beamAngle(diameter: 11.547005383792516, throwDistance: 10)!, 60, accuracy: 1e-9)
        XCTAssertNil(BeamFootprint.throwDistance(forDiameter: 20, beamAngle: 0))
        XCTAssertNil(BeamFootprint.beamAngle(diameter: 0, throwDistance: 10))
    }
}
