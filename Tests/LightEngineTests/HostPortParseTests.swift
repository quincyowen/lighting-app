import XCTest
@testable import LightEngine

final class HostPortParseTests: XCTestCase {
    func testForms() {
        XCTAssertEqual(HostPortParse.parse("127.0.0.1:8721", defaultPort: 80), HostPort(host: "127.0.0.1", port: 8721))
        XCTAssertEqual(HostPortParse.parse("studio.local", defaultPort: 8000), HostPort(host: "studio.local", port: 8000))
        XCTAssertEqual(HostPortParse.parse("[::1]:9000", defaultPort: 1), HostPort(host: "::1", port: 9000))
        XCTAssertEqual(HostPortParse.parse("[fe80::2]", defaultPort: 53), HostPort(host: "fe80::2", port: 53))
        XCTAssertEqual(HostPortParse.parse("::1", defaultPort: 7), HostPort(host: "::1", port: 7))
    }

    func testRejects() {
        XCTAssertNil(HostPortParse.parse("host:0", defaultPort: 80))
        XCTAssertNil(HostPortParse.parse("host:99999", defaultPort: 80))
        XCTAssertNil(HostPortParse.parse(":80", defaultPort: 80))
        XCTAssertNil(HostPortParse.parse("a b:1", defaultPort: 80))
        XCTAssertNil(HostPortParse.parse("[::1", defaultPort: 80))
        XCTAssertNil(HostPortParse.parse("host:x", defaultPort: 80))
        XCTAssertNil(HostPortParse.parse("", defaultPort: 80))
    }
}
