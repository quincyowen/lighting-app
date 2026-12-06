import XCTest
@testable import LightEngine

final class JSONPointerGetTests: XCTestCase {
    func testTokens() {
        XCTAssertEqual(JSONPointerGet.tokens("/a/b"), ["a", "b"])
        XCTAssertEqual(JSONPointerGet.tokens("/a~1b/c~0d"), ["a/b", "c~d"])
        XCTAssertEqual(JSONPointerGet.tokens(""), [])
        XCTAssertEqual(JSONPointerGet.tokens("/"), [""])
        XCTAssertNil(JSONPointerGet.tokens("a"))
    }

    func testValue() {
        let json: [String: Any] = ["fixtures": [["name": "Wash 1"], ["name": "Spot"]], "bpm": 120]
        XCTAssertEqual(JSONPointerGet.value(in: json, pointer: "/fixtures/1/name") as? String, "Spot")
        XCTAssertEqual(JSONPointerGet.value(in: json, pointer: "/bpm") as? Int, 120)
        XCTAssertNil(JSONPointerGet.value(in: json, pointer: "/fixtures/5"))
        XCTAssertNil(JSONPointerGet.value(in: json, pointer: "/fixtures/x"))
        XCTAssertNil(JSONPointerGet.value(in: json, pointer: "/nope"))
        XCTAssertNil(JSONPointerGet.value(in: json, pointer: "/bpm/0"))
    }
}
