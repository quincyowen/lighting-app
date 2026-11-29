import XCTest
@testable import LightEngine

final class OSCStreamFramerTests: XCTestCase {
    func testFrameAndRead() {
        XCTAssertEqual(OSCStreamFramer.frame([9, 8]), [0, 0, 0, 2, 9, 8])
        var r = OSCStreamFramer.Reader()
        let stream = OSCStreamFramer.frame([1, 2, 3]) + OSCStreamFramer.frame([]) + OSCStreamFramer.frame([4])
        XCTAssertEqual(r.feed(Array(stream[0..<2])), [])
        XCTAssertEqual(r.feed(Array(stream[2..<6])), [])
        XCTAssertEqual(r.feed(Array(stream[6...])), [[1, 2, 3], [4]])
        XCTAssertFalse(r.broken)
    }

    func testOversizeBreaks() {
        var r = OSCStreamFramer.Reader(maxPacket: 4)
        XCTAssertEqual(r.feed(OSCStreamFramer.frame([1]) + [0, 0, 0, 5, 1, 2, 3, 4, 5]), [[1]])
        XCTAssertTrue(r.broken)
        XCTAssertEqual(r.feed(OSCStreamFramer.frame([2])), [])
    }
}
