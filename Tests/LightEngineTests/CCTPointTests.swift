import XCTest
@testable import LightEngine

final class CCTPointTests: XCTestCase {
    func testLocusPoints() {
        XCTAssertEqual(CCTPoint.xy(kelvin: 3200), [0.4232, 0.3991])
        XCTAssertEqual(CCTPoint.xy(kelvin: 5600), [0.3301, 0.3391])
        XCTAssertEqual(CCTPoint.xy(kelvin: 2000), [0.5269, 0.4133])
        XCTAssertEqual(CCTPoint.xy(kelvin: 100), CCTPoint.xy(kelvin: 1667))
        XCTAssertEqual(CCTPoint.xy(kelvin: 90000), CCTPoint.xy(kelvin: 25000))
    }

    func testNearestKelvin() {
        XCTAssertEqual(CCTPoint.nearestKelvin(x: 0.3127, y: 0.3290), 6360)
        XCTAssertEqual(CCTPoint.nearestKelvin(x: 0.4232, y: 0.3991), 3200)
        XCTAssertEqual(CCTPoint.nearestKelvin(x: 0.7, y: 0.3), 1670)
    }
}
