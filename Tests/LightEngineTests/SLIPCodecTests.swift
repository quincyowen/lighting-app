import XCTest
@testable import LightEngine

final class SLIPCodecTests: XCTestCase {
    func testEncode() {
        XCTAssertEqual(SLIPCodec.encode([1, 0xC0, 2, 0xDB, 3]), [0xC0, 1, 0xDB, 0xDC, 2, 0xDB, 0xDD, 3, 0xC0])
        XCTAssertEqual(SLIPCodec.encode([]), [0xC0, 0xC0])
    }

    func testDecodeAcrossChunks() {
        var d = SLIPCodec.Decoder()
        let a = SLIPCodec.encode([1, 0xC0, 2])
        let b = SLIPCodec.encode([0xDB, 9])
        let stream = a + b
        XCTAssertEqual(d.feed(Array(stream[0..<3])), [])
        XCTAssertEqual(d.feed(Array(stream[3..<7])), [[1, 0xC0, 2]])
        XCTAssertEqual(d.feed(Array(stream[7...])), [[0xDB, 9]])
        XCTAssertEqual(d.feed([0xC0, 0xC0, 5, 0xDB, 0x41, 0xC0]), [[5, 0x41]])
    }
}
