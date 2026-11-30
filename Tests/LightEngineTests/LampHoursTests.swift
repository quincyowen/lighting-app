import XCTest
@testable import LightEngine

final class LampHoursTests: XCTestCase {
    func testHours() {
        XCTAssertEqual(LampHours.hours(times: [0, 3600, 5400, 9000], levels: [1, 0, 0.5, 1], threshold: 0.01), 2, accuracy: 1e-9)
        XCTAssertEqual(LampHours.hours(times: [0, 1800, 3600], levels: [0.3, 0.3], threshold: 0), 0.5, accuracy: 1e-9)
        XCTAssertEqual(LampHours.hours(times: [0], levels: [1], threshold: 0), 0)
        XCTAssertEqual(LampHours.hours(times: [10, 0], levels: [1, 1], threshold: 0), 0)
    }

    func testService() {
        XCTAssertEqual(LampHours.untilService(total: 1250, every: 500), 250, accuracy: 1e-9)
        XCTAssertEqual(LampHours.untilService(total: 1000, every: 500), 500, accuracy: 1e-9)
        XCTAssertEqual(LampHours.untilService(total: 10, every: 0), 0)
    }
}
