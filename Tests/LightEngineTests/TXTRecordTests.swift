import XCTest
@testable import LightEngine

final class TXTRecordTests: XCTestCase {
    func testEncode() {
        XCTAssertEqual(TXTRecord.encode([("txtvers", "1"), ("tcp", nil), ("", "x"), ("a=b", "c")]), [9] + Array("txtvers=1".utf8) + [3] + Array("tcp".utf8))
        XCTAssertEqual(TXTRecord.encode([]), [0])
        XCTAssertEqual(TXTRecord.encode([("k", String(repeating: "v", count: 300))]).first, 255)
        XCTAssertEqual(TXTRecord.encode([("k", String(repeating: "v", count: 300))]).count, 256)
    }

    func testDecode() {
        let bytes = TXTRecord.encode([("Name", "Sound Church"), ("path", "/osc"), ("name", "second"), ("flag", nil)]) + [0, 2] + Array("=x".utf8)
        XCTAssertEqual(TXTRecord.decode(bytes), ["name": "Sound Church", "path": "/osc", "flag": ""])
        XCTAssertEqual(TXTRecord.decode([0]), [:])
        XCTAssertNil(TXTRecord.decode([5, 65, 66]))
        XCTAssertEqual(TXTRecord.decode(TXTRecord.encode([("eq", "a=b")])), ["eq": "a=b"])
    }
}
