import XCTest
@testable import LightEngine

final class MTCEncoderTests: XCTestCase {
    func testFullFrame() {
        XCTAssertEqual(MTCEncoder.fullFrame(hours: 1, minutes: 2, seconds: 3, frames: 4, rate: 1), [0xF0, 0x7F, 0x7F, 0x01, 0x01, 0x21, 0x02, 0x03, 0x04, 0xF7])
        XCTAssertEqual(MTCEncoder.fullFrame(hours: 23, minutes: 59, seconds: 59, frames: 29, rate: 3), [0xF0, 0x7F, 0x7F, 0x01, 0x01, 0x77, 59, 59, 29, 0xF7])
        XCTAssertNil(MTCEncoder.fullFrame(hours: 0, minutes: 0, seconds: 0, frames: 24, rate: 0))
        XCTAssertNil(MTCEncoder.fullFrame(hours: 24, minutes: 0, seconds: 0, frames: 0, rate: 0))
        XCTAssertNil(MTCEncoder.fullFrame(hours: 0, minutes: 0, seconds: 0, frames: 0, rate: 4))
    }

    func testQuarterFrames() {
        XCTAssertEqual(MTCEncoder.quarterFrames(hours: 1, minutes: 2, seconds: 3, frames: 4, rate: 1),
                       [[0xF1, 0x04], [0xF1, 0x10], [0xF1, 0x23], [0xF1, 0x30], [0xF1, 0x42], [0xF1, 0x50], [0xF1, 0x61], [0xF1, 0x72]])
        XCTAssertEqual(MTCEncoder.quarterFrames(hours: 23, minutes: 45, seconds: 30, frames: 17, rate: 3),
                       [[0xF1, 0x01], [0xF1, 0x11], [0xF1, 0x2E], [0xF1, 0x31], [0xF1, 0x4D], [0xF1, 0x52], [0xF1, 0x67], [0xF1, 0x77]])
        XCTAssertNil(MTCEncoder.quarterFrames(hours: 0, minutes: 60, seconds: 0, frames: 0, rate: 1))
    }
}
