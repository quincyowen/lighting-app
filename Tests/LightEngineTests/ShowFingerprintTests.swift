import XCTest
@testable import LightEngine

final class ShowFingerprintTests: XCTestCase {
    func testVectors() {
        XCTAssertEqual(ShowFingerprint.hex(ShowFingerprint.fnv1a64([])), "cbf29ce484222325")
        XCTAssertEqual(ShowFingerprint.hex(ShowFingerprint.fnv1a64(Array("a".utf8))), "af63dc4c8601ec8c")
        XCTAssertEqual(ShowFingerprint.hex(ShowFingerprint.fnv1a64(Array("foobar".utf8))), "85944171f73967e8")
        XCTAssertEqual(ShowFingerprint.hex(15), "000000000000000f")
    }

    func testOf() throws {
        XCTAssertEqual(try ShowFingerprint.of(["b": 1, "a": 2]), try ShowFingerprint.of(["a": 2, "b": 1]))
        XCTAssertEqual(try ShowFingerprint.of(["a": 2, "b": 1]), ShowFingerprint.hex(ShowFingerprint.fnv1a64(Array(#"{"a":2,"b":1}"#.utf8))))
        XCTAssertEqual(try ShowFingerprint.of(["p": "a/b"]), ShowFingerprint.hex(ShowFingerprint.fnv1a64(Array(#"{"p":"a/b"}"#.utf8))))
        XCTAssertNotEqual(try ShowFingerprint.of(["a": 1]), try ShowFingerprint.of(["a": 2]))
    }
}
