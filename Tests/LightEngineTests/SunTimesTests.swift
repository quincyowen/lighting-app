import XCTest
@testable import LightEngine

final class SunTimesTests: XCTestCase {
    func testDayOfYear() {
        XCTAssertEqual(SunTimes.dayOfYear(year: 2026, month: 1, day: 1), 1)
        XCTAssertEqual(SunTimes.dayOfYear(year: 2026, month: 3, day: 1), 60)
        XCTAssertEqual(SunTimes.dayOfYear(year: 2024, month: 3, day: 1), 61)
        XCTAssertEqual(SunTimes.dayOfYear(year: 2000, month: 12, day: 31), 366)
        XCTAssertEqual(SunTimes.dayOfYear(year: 1900, month: 12, day: 31), 365)
    }

    func testChicago() {
        // Chicago, 21 Jun 2026: sunrise 5:15 CDT (10:15 UTC), sunset 8:29 CDT (01:29 UTC next day).
        let rise = SunTimes.sunriseUTC(year: 2026, month: 6, day: 21, latitude: 41.8781, longitude: -87.6298)!
        let set = SunTimes.sunsetUTC(year: 2026, month: 6, day: 21, latitude: 41.8781, longitude: -87.6298)!
        XCTAssertEqual(rise, 615, accuracy: 3)
        XCTAssertEqual(set, 1529, accuracy: 3)
        // 21 Dec 2026: sunrise 7:15 CST (13:15 UTC), sunset 4:22 CST (22:22 UTC).
        XCTAssertEqual(SunTimes.sunriseUTC(year: 2026, month: 12, day: 21, latitude: 41.8781, longitude: -87.6298)!, 795, accuracy: 3)
        XCTAssertEqual(SunTimes.sunsetUTC(year: 2026, month: 12, day: 21, latitude: 41.8781, longitude: -87.6298)!, 1342, accuracy: 3)
    }

    func testPolar() {
        XCTAssertNil(SunTimes.sunriseUTC(year: 2026, month: 6, day: 21, latitude: 78.2, longitude: 15.6))
        XCTAssertNil(SunTimes.sunsetUTC(year: 2026, month: 12, day: 21, latitude: 78.2, longitude: 15.6))
        XCTAssertNotNil(SunTimes.sunriseUTC(year: 2026, month: 3, day: 20, latitude: 78.2, longitude: 15.6))
    }
}
