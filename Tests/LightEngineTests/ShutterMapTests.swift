import XCTest
@testable import LightEngine

final class ShutterMapTests: XCTestCase {
    let ranges: [ShutterMap.Range] = [
        .init(state: .closed, low: 0, high: 7), .init(state: .open, low: 8, high: 15),
        .init(state: .strobe, low: 16, high: 131), .init(state: .pulse, low: 132, high: 239),
        .init(state: .open, low: 240, high: 255)]

    func testValue() {
        XCTAssertEqual(ShutterMap.value(.closed, speed: 0.9, ranges: ranges), 0)
        XCTAssertEqual(ShutterMap.value(.open, speed: 0.7, ranges: ranges), 8)
        XCTAssertEqual(ShutterMap.value(.strobe, speed: 0, ranges: ranges), 16)
        XCTAssertEqual(ShutterMap.value(.strobe, speed: 1, ranges: ranges), 131)
        XCTAssertEqual(ShutterMap.value(.strobe, speed: 0.5, ranges: ranges), 74)
        XCTAssertEqual(ShutterMap.value(.strobe, speed: 2, ranges: ranges), 131)
        XCTAssertEqual(ShutterMap.value(.pulse, speed: 0.25, ranges: ranges), 159)
        XCTAssertNil(ShutterMap.value(.pulse, speed: 0.5, ranges: Array(ranges.prefix(3))))
    }

    func testState() {
        XCTAssertEqual(ShutterMap.state(forValue: 250, ranges: ranges), .open)
        XCTAssertEqual(ShutterMap.state(forValue: 200, ranges: ranges), .pulse)
        XCTAssertEqual(ShutterMap.state(forValue: 7, ranges: ranges), .closed)
        XCTAssertNil(ShutterMap.state(forValue: 300, ranges: ranges))
    }
}
