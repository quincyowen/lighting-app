import XCTest
@testable import LightEngine

final class HTTPMethodAllowTests: XCTestCase {
    func testIsAllowed() {
        XCTAssertTrue(HTTPMethodAllow.isAllowed("get", allowed: ["GET"]))
        XCTAssertTrue(HTTPMethodAllow.isAllowed("HEAD", allowed: ["GET"]))
        XCTAssertFalse(HTTPMethodAllow.isAllowed("POST", allowed: ["GET"]))
        XCTAssertTrue(HTTPMethodAllow.isAllowed("options", allowed: []))
        XCTAssertFalse(HTTPMethodAllow.isAllowed("HEAD", allowed: ["POST"]))
    }

    func testAllowHeader() {
        XCTAssertEqual(HTTPMethodAllow.allowHeader(["post", "GET"]), "GET, HEAD, POST, OPTIONS")
        XCTAssertEqual(HTTPMethodAllow.allowHeader([]), "OPTIONS")
        XCTAssertEqual(HTTPMethodAllow.allowHeader(["PURGE", "delete", "BIND", " "]), "DELETE, OPTIONS, BIND, PURGE")
    }
}
