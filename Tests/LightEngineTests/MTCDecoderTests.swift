import XCTest
@testable import LightEngine

final class MTCDecoderTests: XCTestCase {
    func feedAll(_ bytes: [UInt8], into d: inout MTCDecoder) -> [Int]? {
        var last: [Int]? = nil
        for (i, b) in bytes.enumerated() {
            last = d.feed(b)
            if i < bytes.count - 1 { XCTAssertNil(last) }
        }
        return last
    }

    func testDecode25() {
        var d = MTCDecoder()
        XCTAssertEqual(feedAll([0x04, 0x10, 0x23, 0x30, 0x42, 0x50, 0x61, 0x72], into: &d), [1, 2, 3, 4, 25])
        XCTAssertNil(d.feed(0x72))
    }

    func testDecode30() {
        var d = MTCDecoder()
        XCTAssertEqual(feedAll([0x0D, 0x11, 0x2B, 0x33, 0x4B, 0x53, 0x67, 0x77], into: &d), [23, 59, 59, 29, 30])
    }

    func testFPS() {
        XCTAssertEqual(MTCDecoder.fps(rateBits: 0), 24)
        XCTAssertEqual(MTCDecoder.fps(rateBits: 1), 25)
        XCTAssertEqual(MTCDecoder.fps(rateBits: 2), 30)
        XCTAssertEqual(MTCDecoder.fps(rateBits: 3), 30)
    }
}
