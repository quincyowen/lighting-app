import XCTest
@testable import LightEngine

final class DMXTimingTests: XCTestCase {
    func testTiming() {
        XCTAssertEqual(DMXTiming.frameMicroseconds(slots: 512), 22760)
        XCTAssertEqual(DMXTiming.frameMicroseconds(slots: 9999), 22760)
        XCTAssertEqual(DMXTiming.frameMicroseconds(slots: 0), 276)
        XCTAssertEqual(DMXTiming.frameMicroseconds(slots: 24, breakUS: 92, mabUS: 12), 1204)
        XCTAssertEqual(DMXTiming.maxRefreshHz(slots: 512), 43.94, accuracy: 0.01)
    }

    func testSlotsFor() {
        XCTAssertEqual(DMXTiming.slotsFor(refreshHz: 40), 512)
        XCTAssertEqual(DMXTiming.slotsFor(refreshHz: 100), 222)
        XCTAssertEqual(DMXTiming.slotsFor(refreshHz: 5000), 0)
    }
}
