import XCTest
@testable import LightEngine

final class EnergyBandTests: XCTestCase {
func testBands() {
        XCTAssertEqual(EnergyBand.band(for: 0), .calm)
        XCTAssertEqual(EnergyBand.band(for: 0.339), .calm)
        XCTAssertEqual(EnergyBand.band(for: 0.34), .medium)
        XCTAssertEqual(EnergyBand.band(for: 0.669), .medium)
        XCTAssertEqual(EnergyBand.band(for: 0.67), .high)
        XCTAssertEqual(EnergyBand.band(for: 5), .high)
        XCTAssertEqual(EnergyBand.band(for: -1), .calm)
    }

    func testRepresentativeValuesRoundTrip() {
        XCTAssertEqual(EnergyBand.allCases.map(\.rawValue), ["Calm", "Medium", "High"])
        for b in EnergyBand.allCases { XCTAssertEqual(EnergyBand.band(for: b.representative), b) }
        XCTAssertEqual(EnergyBand.high.representative, 0.84)
    }
}
