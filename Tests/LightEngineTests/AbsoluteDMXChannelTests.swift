import XCTest
@testable import LightEngine

final class AbsoluteDMXChannelTests: XCTestCase {
    func testAbsolute() {
        XCTAssertEqual(AbsoluteDMXChannel.absolute(universe: 1, channel: 1), 1)
        XCTAssertEqual(AbsoluteDMXChannel.absolute(universe: 2, channel: 1), 513)
        XCTAssertEqual(AbsoluteDMXChannel.absolute(universe: 3, channel: 512), 1536)
        XCTAssertNil(AbsoluteDMXChannel.absolute(universe: 1, channel: 0))
        XCTAssertNil(AbsoluteDMXChannel.absolute(universe: 0, channel: 5))
    }

    func testSplit() {
        let a = AbsoluteDMXChannel.split(512)
        XCTAssertEqual(a?.universe, 1); XCTAssertEqual(a?.channel, 512)
        let b = AbsoluteDMXChannel.split(513)
        XCTAssertEqual(b?.universe, 2); XCTAssertEqual(b?.channel, 1)
        let c = AbsoluteDMXChannel.split(1025)
        XCTAssertEqual(c?.universe, 3); XCTAssertEqual(c?.channel, 1)
        XCTAssertNil(AbsoluteDMXChannel.split(0))
    }
}
