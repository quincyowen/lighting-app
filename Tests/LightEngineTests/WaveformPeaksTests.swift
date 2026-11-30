import XCTest
@testable import LightEngine

final class WaveformPeaksTests: XCTestCase {
    func testPeaks() {
        let s: [Float] = [0, 0.5, -0.25, 1, -1, 0.2, 0.1, -0.1, 0.3, 0]
        XCTAssertEqual(WaveformPeaks.peaks(s, buckets: 2), [[-1, 1], [-0.1, 0.3]])
        XCTAssertEqual(WaveformPeaks.peaks(s, buckets: 3), [[-0.25, 0.5], [-1, 1], [-0.1, 0.3]])
        XCTAssertEqual(WaveformPeaks.peaks([0.5, -0.5], buckets: 10), [[0.5, 0.5], [-0.5, -0.5]])
        XCTAssertEqual(WaveformPeaks.peaks(s, buckets: 0), [])
        XCTAssertEqual(WaveformPeaks.peaks([], buckets: 4), [])
    }

    func testNormalized() {
        XCTAssertEqual(WaveformPeaks.normalized([[-0.25, 0.5], [-0.1, 0.2]]), [[-0.5, 1], [-0.2, 0.4]])
        XCTAssertEqual(WaveformPeaks.normalized([[-0.5, 0.25]]), [[-1, 0.5]])
        XCTAssertEqual(WaveformPeaks.normalized([[0, 0]]), [[0, 0]])
        XCTAssertEqual(WaveformPeaks.normalized([]), [])
    }
}
