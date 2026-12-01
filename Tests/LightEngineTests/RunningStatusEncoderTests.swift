import XCTest
@testable import LightEngine

final class RunningStatusEncoderTests: XCTestCase {
    func testRunning() {
        XCTAssertEqual(RunningStatusEncoder.encode([[0x90, 60, 100], [0x90, 62, 100], [0x80, 60, 0], [0x80, 62, 0]]),
                       [0x90, 60, 100, 62, 100, 0x80, 60, 0, 62, 0])
        XCTAssertEqual(RunningStatusEncoder.encode([[0xB0, 7, 1], [0xF8], [0xB0, 7, 2]]), [0xB0, 7, 1, 0xF8, 7, 2])
        XCTAssertEqual(RunningStatusEncoder.encode([[0xC1, 5], [0xC1, 6], [0xC2, 6]]), [0xC1, 5, 6, 0xC2, 6])
    }

    func testSystemAndJunk() {
        XCTAssertEqual(RunningStatusEncoder.encode([[0x90, 60, 1], [0xF2, 0, 0], [0x90, 61, 1]]), [0x90, 60, 1, 0xF2, 0, 0, 0x90, 61, 1])
        XCTAssertEqual(RunningStatusEncoder.encode([[0x90, 60, 1], [0xF0, 0x7E, 0xF7], [0x90, 61, 1]]), [0x90, 60, 1, 0xF0, 0x7E, 0xF7, 0x90, 61, 1])
        XCTAssertEqual(RunningStatusEncoder.encode([[], [0x40, 1], [0x90, 60, 1], [], [0x90, 61, 1]]), [0x90, 60, 1, 61, 1])
        XCTAssertEqual(RunningStatusEncoder.encode([]), [])
    }
}
