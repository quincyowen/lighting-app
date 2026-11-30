import XCTest
@testable import LightEngine

final class PSNChunkTests: XCTestCase {
    func testHeadersAndChunks() {
        let bytes: [UInt8] = [0x56, 0x67, 0x04, 0x80, 1, 2, 3, 4, 0x01, 0x00, 0x00, 0x00]
        XCTAssertEqual(PSNChunk.header(bytes, at: 0), PSNChunkHeader(id: 0x6756, length: 4, hasSubchunks: true))
        XCTAssertEqual(PSNChunk.chunks(bytes), [PSNChunkHeader(id: 0x6756, length: 4, hasSubchunks: true), PSNChunkHeader(id: 1, length: 0, hasSubchunks: false)])
        let truncated: [UInt8] = [0x01, 0x00, 0x08, 0x00, 1, 2]
        XCTAssertEqual(PSNChunk.header(truncated, at: 0), PSNChunkHeader(id: 1, length: 8, hasSubchunks: false))
        XCTAssertEqual(PSNChunk.chunks(truncated), [])
        XCTAssertNil(PSNChunk.header(bytes, at: 9))
        XCTAssertNil(PSNChunk.header(bytes, at: -1))
    }

    func testFloat3() {
        let bytes: [UInt8] = [9, 0, 0, 0x80, 0x3F, 0, 0, 0, 0x40, 0, 0, 0, 0xBF]
        XCTAssertEqual(PSNChunk.float3(bytes, at: 1), [1.0, 2.0, -0.5])
        XCTAssertNil(PSNChunk.float3(bytes, at: 2))
    }
}
