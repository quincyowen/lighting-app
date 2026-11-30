import XCTest
@testable import LightEngine

final class BeamBlendTests: XCTestCase {
    private func close(_ a: [Double], _ b: [Double], line: UInt = #line) {
        XCTAssertEqual(a.count, b.count, line: line)
        for (x, y) in zip(a, b) { XCTAssertEqual(x, y, accuracy: 1e-9, line: line) }
    }

    func testMix() {
        close(BeamBlend.mix(colors: [[1, 0, 0], [0, 0, 1]], intensities: [1, 0.5]), [1, 0, 0.5])
        close(BeamBlend.mix(colors: [[1, 0.5, 0], [1, 0.75, 0]], intensities: [0.8, 0.8]), [1, 1, 0])
        close(BeamBlend.mix(colors: [[1, 1, 1], [1, 2], [0, 1, 0]], intensities: [0.2, 1, 2]), [0.2, 1, 0.2])
        close(BeamBlend.mix(colors: [[1, 1, 1]], intensities: []), [0, 0, 0])
    }

    func testAlpha() {
        XCTAssertEqual(BeamBlend.alpha(intensity: 1), 0.6, accuracy: 1e-12)
        XCTAssertEqual(BeamBlend.alpha(intensity: 0.25, gamma: 2), 0.3, accuracy: 1e-12)
        XCTAssertEqual(BeamBlend.alpha(intensity: 0.5, gamma: 0, maxAlpha: 1), 0.5, accuracy: 1e-12)
        XCTAssertEqual(BeamBlend.alpha(intensity: -1), 0, accuracy: 1e-12)
    }
}
