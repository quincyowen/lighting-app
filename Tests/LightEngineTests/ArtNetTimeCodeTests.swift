import XCTest
@testable import LightEngine

final class ArtNetTimeCodeTests: XCTestCase {
    func testEncodeDecode() {
        let v = ArtNetTimeCode.Value(hours: 1, minutes: 2, seconds: 3, frames: 4, type: 1)
        let b = ArtNetTimeCode.encode(v)
        XCTAssertEqual(b.count, 19)
        XCTAssertEqual(String(bytes: b[0..<7], encoding: .ascii), "Art-Net")
        XCTAssertEqual(Array(b[7...18]), [0, 0x00, 0x97, 0, 14, 0, 0, 4, 3, 2, 1, 1])
        XCTAssertEqual(ArtNetTimeCode.decode(b), v)
        XCTAssertEqual(ArtNetTimeCode.encode(.init(hours: 300, minutes: -1, seconds: 0, frames: 0, type: 3))[16...17], [0, 255])
        var bad = b
        bad[18] = 4
        XCTAssertNil(ArtNetTimeCode.decode(bad))
        XCTAssertNil(ArtNetTimeCode.decode(Array(b.prefix(18))))
    }

    func testSyncAndFPS() {
        let s = ArtNetTimeCode.encodeSync()
        XCTAssertEqual(s.count, 14)
        XCTAssertEqual(Array(s[7...13]), [0, 0x00, 0x52, 0, 14, 0, 0])
        XCTAssertNil(ArtNetTimeCode.decode(s))
        XCTAssertEqual(ArtNetTimeCode.fps(type: 0), 24)
        XCTAssertEqual(ArtNetTimeCode.fps(type: 2), 29.97)
        XCTAssertEqual(ArtNetTimeCode.fps(type: 9), 30)
    }
}
