import XCTest
@testable import LightEngine

final class ContentTypeJSONTests: XCTestCase {
    func testIsJSON() {
        XCTAssertTrue(ContentTypeJSON.isJSON("application/json"))
        XCTAssertTrue(ContentTypeJSON.isJSON("Application/JSON; charset=utf-8"))
        XCTAssertTrue(ContentTypeJSON.isJSON("application/vnd.api+json"))
        XCTAssertFalse(ContentTypeJSON.isJSON("text/plain"))
        XCTAssertFalse(ContentTypeJSON.isJSON(nil))
        XCTAssertFalse(ContentTypeJSON.isJSON(""))
    }

    func testParts() {
        XCTAssertEqual(ContentTypeJSON.charset("application/json; Charset=\"UTF-8\""), "utf-8")
        XCTAssertNil(ContentTypeJSON.charset("application/json"))
        XCTAssertEqual(ContentTypeJSON.mediaType(" text/html ;x=1"), "text/html")
        XCTAssertNil(ContentTypeJSON.mediaType(nil))
    }
}
