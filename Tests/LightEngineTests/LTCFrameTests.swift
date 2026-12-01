import XCTest
@testable import LightEngine

final class LTCFrameTests: XCTestCase {
    func testEncodeLayout() {
        let b = LTCFrame.encode(hours: 12, minutes: 34, seconds: 56, frames: 27, dropFrame: true)
        XCTAssertEqual(b.count, 80)
        XCTAssertEqual(Array(b[0..<4]), [1, 1, 1, 0])
        XCTAssertEqual(Array(b[8..<10]), [0, 1])
        XCTAssertEqual(b[10], 1)
        XCTAssertEqual(Array(b[16..<20]), [0, 1, 1, 0])
        XCTAssertEqual(Array(b[24..<27]), [1, 0, 1])
        XCTAssertEqual(Array(b[56..<58]), [1, 0])
        XCTAssertEqual(Array(b[64..<80]), [0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,1])
        XCTAssertEqual(LTCFrame.encode(hours: 24, minutes: 0, seconds: 0, frames: 0, dropFrame: false), [])
    }

    func testDecode() {
        XCTAssertEqual(LTCFrame.decode(LTCFrame.encode(hours: 12, minutes: 34, seconds: 56, frames: 27, dropFrame: true)), [12, 34, 56, 27, 1])
        XCTAssertEqual(LTCFrame.decode(LTCFrame.encode(hours: 0, minutes: 0, seconds: 0, frames: 0, dropFrame: false)), [0, 0, 0, 0, 0])
        var bad = LTCFrame.encode(hours: 1, minutes: 2, seconds: 3, frames: 4, dropFrame: false)
        bad[79] = 0
        XCTAssertNil(LTCFrame.decode(bad))
        var digit = LTCFrame.encode(hours: 1, minutes: 2, seconds: 3, frames: 4, dropFrame: false)
        digit[16] = 0; digit[17] = 1; digit[18] = 0; digit[19] = 1
        XCTAssertNil(LTCFrame.decode(digit))
        var two = LTCFrame.encode(hours: 1, minutes: 2, seconds: 3, frames: 4, dropFrame: false)
        two[5] = 2
        XCTAssertNil(LTCFrame.decode(two))
        XCTAssertNil(LTCFrame.decode([0, 1]))
    }
}
