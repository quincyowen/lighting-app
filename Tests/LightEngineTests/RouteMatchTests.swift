import XCTest
@testable import LightEngine

final class RouteMatchTests: XCTestCase {
    func testParams() {
        XCTAssertEqual(RouteMatch.match(pattern: "/api/cue/:id/go", path: "/api/cue/12.5/go"), ["id": "12.5"])
        XCTAssertEqual(RouteMatch.match(pattern: "/api/cue/:id/go", path: "/api/cue/12/go/?fast=1"), ["id": "12"])
        XCTAssertEqual(RouteMatch.match(pattern: "/api/:list/:cue", path: "//api/Main%20List/3"), ["list": "Main List", "cue": "3"])
        XCTAssertEqual(RouteMatch.match(pattern: "/api/status", path: "/api/status"), [:])
        XCTAssertNil(RouteMatch.match(pattern: "/api/status", path: "/api/Status"))
        XCTAssertNil(RouteMatch.match(pattern: "/api/cue/:id/go", path: "/api/cue/go"))
        XCTAssertNil(RouteMatch.match(pattern: "/api/cue/:id", path: "/api/cue/1/go"))
    }

    func testWildcard() {
        XCTAssertEqual(RouteMatch.match(pattern: "/files/*", path: "/files/shows/sunday%201.json"), ["*": "shows/sunday 1.json"])
        XCTAssertNil(RouteMatch.match(pattern: "/files/*", path: "/files/"))
        XCTAssertEqual(RouteMatch.match(pattern: "/exec/:page/*", path: "/exec/2/5/flash"), ["page": "2", "*": "5/flash"])
    }
}
