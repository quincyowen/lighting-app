import XCTest
@testable import LightEngine

final class HTTPRequestHeadTests: XCTestCase {
    func testHeaderEnd() {
        XCTAssertEqual(HTTPRequestHead.headerEnd(Array("GET / HTTP/1.1\r\nA: b\r\n\r\nbody".utf8)), 24)
        XCTAssertNil(HTTPRequestHead.headerEnd(Array("GET / HTTP/1.1\r\n".utf8)))
        XCTAssertNil(HTTPRequestHead.headerEnd([13, 10]))
    }

    func testParse() {
        let r = HTTPRequestHead.parse("post /api/cue%201/go?level=0.5&name=Easter+Sunday&flag&=x&level=1 HTTP/1.1\r\nHost: 10.0.0.2\r\nContent-Length:  12 \r\nbogus line\r\nX-Two: a: b\r\n\r\nignored: yes")
        XCTAssertEqual(r?.method, "POST")
        XCTAssertEqual(r?.path, "/api/cue 1/go")
        XCTAssertEqual(r?.query, ["level": "1", "name": "Easter Sunday", "flag": ""])
        XCTAssertEqual(r?.headers, ["host": "10.0.0.2", "content-length": "12", "x-two": "a: b"])
        XCTAssertEqual(r?.contentLength, 12)
    }

    func testRejects() {
        XCTAssertNil(HTTPRequestHead.parse("GET /"))
        XCTAssertNil(HTTPRequestHead.parse("GET / HTTP/2\r\n\r\n"))
        XCTAssertNil(HTTPRequestHead.parse("G3T / HTTP/1.1\r\n\r\n"))
        XCTAssertEqual(HTTPRequestHead.parse("GET /x HTTP/1.0\r\nContent-Length: -4\r\n\r\n")?.contentLength, 0)
        XCTAssertEqual(HTTPRequestHead.percentDecode("a%zz"), "a%zz")
    }
}
