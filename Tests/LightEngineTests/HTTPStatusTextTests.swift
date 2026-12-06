import XCTest
@testable import LightEngine

final class HTTPStatusTextTests: XCTestCase {
    func testTexts() {
        XCTAssertEqual(HTTPStatusText.text(200), "OK")
        XCTAssertEqual(HTTPStatusText.text(204), "No Content")
        XCTAssertEqual(HTTPStatusText.text(404), "Not Found")
        XCTAssertEqual(HTTPStatusText.text(405), "Method Not Allowed")
        XCTAssertEqual(HTTPStatusText.text(503), "Service Unavailable")
        XCTAssertEqual(HTTPStatusText.text(418), "Unknown")
    }

    func testStatusLine() {
        XCTAssertEqual(HTTPStatusText.statusLine(200), "HTTP/1.1 200 OK")
        XCTAssertEqual(HTTPStatusText.statusLine(429), "HTTP/1.1 429 Too Many Requests")
    }
}
