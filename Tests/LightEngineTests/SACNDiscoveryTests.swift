import XCTest
@testable import LightEngine

final class SACNDiscoveryTests: XCTestCase {
    func testPages() {
        XCTAssertEqual(SACNDiscovery.pages([3, 1, 3, 0, 64000, 2]), [[1, 2, 3]])
        XCTAssertEqual(SACNDiscovery.pages([]), [[]])
        XCTAssertEqual(SACNDiscovery.pages(Array(1...1100)).map(\.count), [512, 512, 76])
        XCTAssertEqual(SACNDiscovery.pages(Array(1...1100))[1].first, 513)
    }

    func testEncodeLayout() {
        let b = SACNDiscovery.encode(cid: [1, 2, 3], sourceName: "Sound Church", page: 0, lastPage: 1, universes: [1, 2, 300])
        XCTAssertEqual(b.count, 126)
        XCTAssertEqual(Array(b[0...3]), [0x00, 0x10, 0, 0])
        XCTAssertEqual(String(bytes: b[4...12], encoding: .ascii), "ASC-E1.17")
        XCTAssertEqual(Array(b[16...21]), [0x70, 0x6E, 0, 0, 0, 8])
        XCTAssertEqual(Array(b[22...25]), [1, 2, 3, 0])
        XCTAssertEqual(Array(b[38...43]), [0x70, 0x58, 0, 0, 0, 2])
        XCTAssertEqual(String(bytes: b[44...55], encoding: .utf8), "Sound Church")
        XCTAssertEqual(b[56], 0)
        XCTAssertEqual(Array(b[112...119]), [0x70, 0x0E, 0, 0, 0, 1, 0, 1])
        XCTAssertEqual(Array(b[120...125]), [0, 1, 0, 2, 0x01, 0x2C])
    }

    func testDecode() {
        let b = SACNDiscovery.encode(cid: [], sourceName: String(repeating: "x", count: 80), page: 2, lastPage: 3, universes: [7, 513])
        XCTAssertEqual(b[106], UInt8(ascii: "x"))
        XCTAssertEqual(b[107], 0)
        let d = SACNDiscovery.decode(b)
        XCTAssertEqual(d?.page, 2)
        XCTAssertEqual(d?.lastPage, 3)
        XCTAssertEqual(d?.universes, [7, 513])
        var bad = b
        bad[117] = 2
        XCTAssertNil(SACNDiscovery.decode(bad))
        XCTAssertNil(SACNDiscovery.decode(Array(b.prefix(121))))
        XCTAssertNil(SACNDiscovery.decode([0, 1]))
    }
}
