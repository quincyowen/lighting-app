import XCTest
@testable import LightEngine

final class BearerTokenTests: XCTestCase {
    func testExtract() {
        XCTAssertEqual(BearerToken.extract("Bearer abc123"), "abc123")
        XCTAssertEqual(BearerToken.extract("  bearer   xyz "), "xyz")
        XCTAssertNil(BearerToken.extract("Basic abc"))
        XCTAssertNil(BearerToken.extract("Bearer "))
        XCTAssertNil(BearerToken.extract("Bearer"))
        XCTAssertNil(BearerToken.extract(nil))
    }

    func testMatches() {
        XCTAssertTrue(BearerToken.matches("Bearer s3", expected: "s3"))
        XCTAssertFalse(BearerToken.matches("Bearer s3", expected: "s4"))
        XCTAssertFalse(BearerToken.matches("Bearer s3", expected: ""))
        XCTAssertFalse(BearerToken.matches(nil, expected: "s3"))
    }
}
