import XCTest
@testable import LightEngine

final class ChannelCheckTests: XCTestCase {
    func testFrame() {
        let f = ChannelCheck.frame(address: 101, footprint: 16, channel: 3)!
        XCTAssertEqual(f.count, 512)
        XCTAssertEqual(f[102], 255)
        XCTAssertEqual(f.reduce(0) { $0 + Int($1) }, 255)
        XCTAssertEqual(ChannelCheck.frame(address: 505, footprint: 8, channel: 8, level: 128)?[511], 128)
        XCTAssertNil(ChannelCheck.frame(address: 506, footprint: 8, channel: 1))
        XCTAssertNil(ChannelCheck.frame(address: 1, footprint: 8, channel: 9))
        XCTAssertNil(ChannelCheck.frame(address: 0, footprint: 8, channel: 1))
    }

    func testStep() {
        XCTAssertEqual(ChannelCheck.step(16, footprint: 16, by: 1), 1)
        XCTAssertEqual(ChannelCheck.step(1, footprint: 16, by: -1), 16)
        XCTAssertEqual(ChannelCheck.step(3, footprint: 4, by: 10), 1)
        XCTAssertEqual(ChannelCheck.step(5, footprint: 0, by: 1), 1)
    }
}
