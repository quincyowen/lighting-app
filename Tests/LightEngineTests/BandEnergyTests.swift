import XCTest
@testable import LightEngine

final class BandEnergyTests: XCTestCase {
    func testBins() {
        XCTAssertEqual(BandEnergy.binFrequency(3, count: 8, sampleRate: 16000), 3000)
        XCTAssertEqual(BandEnergy.binFrequency(3, count: 0, sampleRate: 16000), 0)
    }

    func testBands() {
        let mags: [Double] = [100, 2, 1, 3, 1, 1, 2, 2]
        let b = BandEnergy.bands(magnitudes: mags, sampleRate: 16000, lowCut: 1500, highCut: 4000)
        XCTAssertEqual(b.low, 4)
        XCTAssertEqual(b.mid, 5)
        XCTAssertEqual(b.high, 2.5)
        let none = BandEnergy.bands(magnitudes: [9, 1], sampleRate: 16000, lowCut: 100, highCut: 200)
        XCTAssertEqual(none.low, 0)
        XCTAssertEqual(none.mid, 0)
        XCTAssertEqual(none.high, 1)
        XCTAssertEqual(BandEnergy.bands(magnitudes: [], sampleRate: 48000).low, 0)
    }
}
