import XCTest
@testable import LightEngine

final class ChunkRangesTests: XCTestCase {
    func testChunks() {
        XCTAssertEqual(ChunkRanges.ranges(count: 10, size: 4), [0..<4, 4..<8, 8..<10])
        XCTAssertEqual(ChunkRanges.ranges(count: 8, size: 4), [0..<4, 4..<8])
        XCTAssertEqual(ChunkRanges.ranges(count: 3, size: 10), [0..<3])
    }

    func testEmpty() {
        XCTAssertEqual(ChunkRanges.ranges(count: 0, size: 4), [])
        XCTAssertEqual(ChunkRanges.ranges(count: 5, size: 0), [])
        XCTAssertEqual(ChunkRanges.ranges(count: -2, size: 3), [])
    }
}
