import XCTest
@testable import LightEngine

final class StageCoordTextTests: XCTestCase {
func testZones() {
        XCTAssertEqual(StageCoordText.text(x: 0.25, y: 0.8), "SL 25% / DS 80%")
        XCTAssertEqual(StageCoordText.text(x: 0.5, y: 0.5), "C 50% / MS 50%")
        XCTAssertEqual(StageCoordText.text(x: 0.9, y: 0.1), "SR 90% / US 10%")
    }

    func testClampAndEdges() {
        XCTAssertEqual(StageCoordText.text(x: 1.7, y: -3), "SR 100% / US 0%")
        XCTAssertEqual(StageCoordText.text(x: 0.4, y: 0.6), "C 40% / MS 60%")
    }
}
