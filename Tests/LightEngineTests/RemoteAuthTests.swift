import XCTest
@testable import LightEngine

final class RemoteAuthTests: XCTestCase {
    func testBearer() {
        XCTAssertEqual(RemoteAuth.bearer("Bearer abc123"), "abc123")
        XCTAssertEqual(RemoteAuth.bearer("  bearer    xyz  "), "xyz")
        XCTAssertNil(RemoteAuth.bearer("Basic abc"))
        XCTAssertNil(RemoteAuth.bearer("Bearerabc"))
        XCTAssertNil(RemoteAuth.bearer("Bearer "))
        XCTAssertNil(RemoteAuth.bearer("Bearer a b"))
        XCTAssertNil(RemoteAuth.bearer(nil))
    }

    func testCompareAndAuthorize() {
        XCTAssertTrue(RemoteAuth.constantTimeEquals("s3cret", "s3cret"))
        XCTAssertFalse(RemoteAuth.constantTimeEquals("s3cret", "s3creT"))
        XCTAssertFalse(RemoteAuth.constantTimeEquals("s3cret", "s3cret!"))
        XCTAssertTrue(RemoteAuth.authorized(header: "Bearer s3cret", token: "s3cret"))
        XCTAssertFalse(RemoteAuth.authorized(header: "Bearer other", token: "s3cret"))
        XCTAssertFalse(RemoteAuth.authorized(header: "Bearer x", token: ""))
        XCTAssertFalse(RemoteAuth.authorized(header: nil, token: "s3cret"))
    }
}
