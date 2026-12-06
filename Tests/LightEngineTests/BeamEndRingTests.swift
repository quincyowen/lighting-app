import XCTest
@testable import LightEngine

final class BeamEndRingTests: XCTestCase {
    func testDownwardBeam() {
        let ps = BeamEndRing.points(apex: [0, 5, 0], direction: [0, -1, 0], length: 5, beamAngleDegrees: 90, segments: 4)
        XCTAssertEqual(ps.count, 4)
        XCTAssertEqual(ps[0][0], 0, accuracy: 1e-9)
        XCTAssertEqual(ps[0][1], 0, accuracy: 1e-9)
        XCTAssertEqual(ps[0][2], 5, accuracy: 1e-9)
        for p in ps {
            XCTAssertEqual(p[1], 0, accuracy: 1e-9)
            XCTAssertEqual((p[0] * p[0] + p[2] * p[2]).squareRoot(), 5, accuracy: 1e-9)
        }
    }

    func testTiltedBeamStaysOnTheCone() {
        let ps = BeamEndRing.points(apex: [1, 2, 3], direction: [1, -1, 0.5], length: 4, beamAngleDegrees: 20, segments: 12)
        XCTAssertEqual(ps.count, 12)
        let n = (1.0 + 1 + 0.25).squareRoot()
        let d = [1 / n, -1 / n, 0.5 / n]
        let c = [1 + d[0] * 4, 2 + d[1] * 4, 3 + d[2] * 4]
        for p in ps {
            let v = [p[0] - c[0], p[1] - c[1], p[2] - c[2]]
            XCTAssertEqual((v[0] * v[0] + v[1] * v[1] + v[2] * v[2]).squareRoot(), 4 * tan(10 * Double.pi / 180), accuracy: 1e-9)
            XCTAssertEqual(v[0] * d[0] + v[1] * d[1] + v[2] * d[2], 0, accuracy: 1e-9)
        }
    }

    func testRejects() {
        XCTAssertEqual(BeamEndRing.points(apex: [0, 5, 0], direction: [0, 0, 0], length: 5, beamAngleDegrees: 30, segments: 8).count, 0)
        XCTAssertEqual(BeamEndRing.points(apex: [0, 5, 0], direction: [0, -1, 0], length: 5, beamAngleDegrees: 30, segments: 2).count, 0)
        XCTAssertEqual(BeamEndRing.points(apex: [0, 5, 0], direction: [0, -1, 0], length: 0, beamAngleDegrees: 30, segments: 8).count, 0)
        XCTAssertEqual(BeamEndRing.points(apex: [0, 5, 0], direction: [0, -1, 0], length: 5, beamAngleDegrees: 180, segments: 8).count, 0)
    }
}
