import XCTest
@testable import LightEngine

final class EnttecProTests: XCTestCase {
    func testFrames() {
        XCTAssertEqual(EnttecPro.frame(label: 3, data: [1, 2]), [0x7E, 3, 2, 0, 1, 2, 0xE7])
        XCTAssertNil(EnttecPro.frame(label: 3, data: [UInt8](repeating: 0, count: 601)))
        let short = EnttecPro.sendDMX([255, 128])
        XCTAssertEqual(short.count, 30)
        XCTAssertEqual(Array(short[0..<7]), [0x7E, 6, 25, 0, 0, 255, 128])
        XCTAssertEqual(short.last, 0xE7)
        let full = EnttecPro.sendDMX([UInt8](repeating: 9, count: 600))
        XCTAssertEqual(Array(full[0..<4]), [0x7E, 6, 0x01, 0x02])
        XCTAssertEqual(full.count, 518)
    }

    func testParse() {
        var buf: [UInt8] = [0x00, 0x7E, 5, 2, 0, 0, 7, 0xE7, 0x7E, 3, 0, 0, 0xE7, 0x7E, 6, 3, 0]
        XCTAssertEqual(EnttecPro.parse(&buf), [[5, 0, 7], [3]])
        XCTAssertEqual(buf, [0x7E, 6, 3, 0])
        buf += [1, 2, 3, 0xE7]
        XCTAssertEqual(EnttecPro.parse(&buf), [[6, 1, 2, 3]])
        XCTAssertEqual(buf, [])
        var bad: [UInt8] = [0x7E, 5, 1, 0, 9, 0x00, 0x7E, 10, 0, 0, 0xE7]
        XCTAssertEqual(EnttecPro.parse(&bad), [[10]])
        var huge: [UInt8] = [0x7E, 5, 0xFF, 0xFF, 0x7E, 4, 0, 0, 0xE7]
        XCTAssertEqual(EnttecPro.parse(&huge), [[4]])
    }

    func testSerial() {
        XCTAssertEqual(EnttecPro.serialNumber([0x78, 0x56, 0x34, 0x12]), "12345678")
        XCTAssertEqual(EnttecPro.serialNumber([0x01, 0x00, 0x00, 0x00]), "00000001")
        XCTAssertNil(EnttecPro.serialNumber([0x7A, 0x56, 0x34, 0x12]))
        XCTAssertNil(EnttecPro.serialNumber([0x78, 0x56, 0x34]))
    }
}
