import XCTest
@testable import LightEngine

final class X32AddressTests: XCTestCase {
    func testBuild() {
        XCTAssertEqual(X32Address.mute(channel: 1), "/ch/01/mix/on")
        XCTAssertEqual(X32Address.mute(channel: 12), "/ch/12/mix/on")
        XCTAssertEqual(X32Address.fader(channel: 32), "/ch/32/mix/fader")
        XCTAssertNil(X32Address.mute(channel: 33))
        XCTAssertNil(X32Address.fader(channel: 0))
    }

    func testParse() {
        XCTAssertEqual(X32Address.channel(of: "/ch/07/mix/on"), 7)
        XCTAssertEqual(X32Address.channel(of: "/ch/32/mix/fader"), 32)
        XCTAssertEqual(X32Address.channel(of: "/ch/15"), 15)
        XCTAssertNil(X32Address.channel(of: "/ch/7/mix/on"))
        XCTAssertNil(X32Address.channel(of: "/bus/01/mix/on"))
        XCTAssertNil(X32Address.channel(of: "/ch/00/mix"))
        XCTAssertNil(X32Address.channel(of: "/ch/33/mix"))
        XCTAssertNil(X32Address.channel(of: "ch/01/mix"))
        XCTAssertNil(X32Address.channel(of: "/ch/1a/mix"))
    }
}
