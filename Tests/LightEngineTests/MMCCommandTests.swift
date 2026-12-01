import XCTest
@testable import LightEngine

final class MMCCommandTests: XCTestCase {
    func testCommand() {
        XCTAssertEqual(MMCCommand.command(0x02, device: 0x7F), [0xF0, 0x7F, 0x7F, 0x06, 0x02, 0xF7])
        XCTAssertEqual(MMCCommand.command(0x01, device: 0x85), [0xF0, 0x7F, 0x05, 0x06, 0x01, 0xF7])
        XCTAssertEqual(MMCCommand.parse([0xF0, 0x7F, 0x10, 0x06, 0x09, 0xF7]), [16, 9])
        XCTAssertNil(MMCCommand.parse([0xF0, 0x7E, 0x10, 0x06, 0x09, 0xF7]))
        XCTAssertNil(MMCCommand.parse([0xF0, 0x7F, 0x10, 0x06, 0x09]))
    }

    func testLocate() {
        let b = MMCCommand.locate(hours: 1, minutes: 2, seconds: 3, frames: 4, rate: 1, device: 0x7F)
        XCTAssertEqual(b, [0xF0, 0x7F, 0x7F, 0x06, 0x44, 0x06, 0x01, 0x21, 2, 3, 4, 0, 0xF7])
        XCTAssertEqual(MMCCommand.parseLocate(b ?? []), [1, 2, 3, 4, 1])
        XCTAssertEqual(MMCCommand.parseLocate(MMCCommand.locate(hours: 23, minutes: 59, seconds: 59, frames: 29, rate: 3, device: 0) ?? []), [23, 59, 59, 29, 3])
        XCTAssertNil(MMCCommand.locate(hours: 24, minutes: 0, seconds: 0, frames: 0, rate: 0, device: 0))
        XCTAssertNil(MMCCommand.locate(hours: 0, minutes: 0, seconds: 0, frames: 30, rate: 0, device: 0))
        XCTAssertNil(MMCCommand.locate(hours: 0, minutes: 0, seconds: 0, frames: 0, rate: 4, device: 0))
        XCTAssertNil(MMCCommand.parseLocate([0xF0, 0x7F, 0x7F, 0x06, 0x02, 0xF7]))
    }
}
