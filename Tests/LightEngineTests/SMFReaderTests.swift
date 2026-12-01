import XCTest
@testable import LightEngine

final class SMFReaderTests: XCTestCase {
    func chunk(_ id: String, _ body: [UInt8]) -> [UInt8] {
        let n = body.count
        return Array(id.utf8) + [UInt8(n >> 24 & 0xFF), UInt8(n >> 16 & 0xFF), UInt8(n >> 8 & 0xFF), UInt8(n & 0xFF)] + body
    }

    func testVarLen() {
        XCTAssertEqual(SMFReader.readVarLen([0x00], at: 0), [0, 1])
        XCTAssertEqual(SMFReader.readVarLen([0x7F], at: 0), [127, 1])
        XCTAssertEqual(SMFReader.readVarLen([0x05, 0x81, 0x00], at: 1), [128, 2])
        XCTAssertEqual(SMFReader.readVarLen([0xFF, 0xFF, 0xFF, 0x7F], at: 0), [0x0FFFFFFF, 4])
        XCTAssertNil(SMFReader.readVarLen([0xFF, 0xFF, 0xFF, 0xFF, 0x00], at: 0))
        XCTAssertNil(SMFReader.readVarLen([0x81], at: 0))
        XCTAssertNil(SMFReader.readVarLen([0x01], at: 3))
    }

    func testFile() {
        let head = chunk("MThd", [0, 1, 0, 2, 0x01, 0xE0])
        let t0 = chunk("MTrk", [0x00, 0xFF, 0x51, 0x03, 0x07, 0xA1, 0x20,
                                0x83, 0x60, 0xFF, 0x06, 0x05] + Array("Verse".utf8) + [0x00, 0xFF, 0x2F, 0x00])
        let t1 = chunk("MTrk", [0x00, 0x90, 60, 100, 0x60, 60, 0, 0x00, 0xC0, 5, 0x10, 0xF0, 0x02, 0x7E, 0xF7,
                                0x20, 0xFF, 0x01, 0x02, 0x68, 0x69, 0x00, 0xFF, 0x2F, 0x00])
        let file = head + chunk("XFIH", [1, 2, 3]) + t0 + t1
        XCTAssertEqual(SMFReader.header(file), [1, 2, 480])
        XCTAssertEqual(SMFReader.metaEvents(file), [
            SMFMeta(track: 0, tick: 0, type: 0x51, data: [0x07, 0xA1, 0x20]),
            SMFMeta(track: 0, tick: 480, type: 0x06, data: Array("Verse".utf8)),
            SMFMeta(track: 0, tick: 480, type: 0x2F, data: []),
            SMFMeta(track: 1, tick: 144, type: 0x01, data: [0x68, 0x69]),
            SMFMeta(track: 1, tick: 144, type: 0x2F, data: []),
        ])
    }

    func testMalformed() {
        let head = chunk("MThd", [0, 0, 0, 1, 0, 96])
        XCTAssertNil(SMFReader.header(Array("MTrk".utf8) + [0, 0, 0, 6, 0, 0, 0, 1, 0, 96]))
        XCTAssertNil(SMFReader.metaEvents(head + chunk("MTrk", [0x00, 60, 100])))
        XCTAssertNil(SMFReader.metaEvents(head + chunk("MTrk", [0x00, 0xFF, 0x06, 0x05, 0x41])))
        XCTAssertNil(SMFReader.metaEvents(head + Array("MTrk".utf8) + [0, 0, 0, 9, 0x00]))
        XCTAssertEqual(SMFReader.metaEvents(head), [])
    }
}
