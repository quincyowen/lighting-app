import XCTest
@testable import LightEngine

final class RDMDiscoveryTests: XCTestCase {
    private let euid: [UInt8] = [0xEF, 0x5D, 0xEB, 0x55, 0xAA, 0x55, 0xAA, 0x55, 0xAA, 0x55, 0xAA, 0x7F]
    private let checksum: [UInt8] = [0xAE, 0x57, 0xBA, 0xF7]

    func testDecode() {
        XCTAssertEqual(RDMDiscovery.decode([0xFE, 0xFE, 0xFE, 0xAA] + euid + checksum), [0x4D41, 42])
        XCTAssertEqual(RDMDiscovery.decode([0xAA] + euid + checksum + [0x00]), [0x4D41, 42])
        XCTAssertNil(RDMDiscovery.decode([0xFE, 0xAA] + euid + [0xAE, 0x57, 0xBB, 0xF7]))
        XCTAssertNil(RDMDiscovery.decode([0xFE, 0xAA] + euid))
        XCTAssertNil(RDMDiscovery.decode([UInt8](repeating: 0xFE, count: 8) + [0xAA] + euid + checksum))
    }

    func testSplit() {
        XCTAssertEqual(RDMDiscovery.split(lo: 0, hi: 0xFFFFFFFFFFFE), [[0, 0x7FFFFFFFFFFF], [0x800000000000, 0xFFFFFFFFFFFE]])
        XCTAssertEqual(RDMDiscovery.split(lo: 4, hi: 5), [[4, 4], [5, 5]])
        XCTAssertEqual(RDMDiscovery.split(lo: 7, hi: 7), [[7, 7]])
        XCTAssertEqual(RDMDiscovery.split(lo: 8, hi: 7), [])
    }
}
