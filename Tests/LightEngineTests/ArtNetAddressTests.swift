import XCTest
@testable import LightEngine

final class ArtNetAddressTests: XCTestCase {
    func testPortAddress() {
        XCTAssertEqual(ArtNetAddress.portAddress(net: 1, subnet: 2, universe: 3), 291)
        XCTAssertEqual(ArtNetAddress.split(291), [1, 2, 3])
        XCTAssertEqual(ArtNetAddress.split(0x7FFF), [127, 15, 15])
        XCTAssertEqual(ArtNetAddress.format(291), "1:2:3")
    }

    func testOneBased() {
        XCTAssertEqual(ArtNetAddress.fromOneBased(1), 0)
        XCTAssertEqual(ArtNetAddress.fromOneBased(17), 16)
        XCTAssertEqual(ArtNetAddress.fromOneBased(0), 0)
    }
}
