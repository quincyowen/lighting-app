import XCTest
@testable import LightEngine

final class NetworkLoadTests: XCTestCase {
    func testLoad() {
        XCTAssertEqual(NetworkLoad.artNetBitsPerSecond(universes: 64, fps: 44), 12976128)
        XCTAssertEqual(NetworkLoad.artNetBitsPerSecond(universes: 1, fps: 44), 202752)
        XCTAssertEqual(NetworkLoad.artNetBitsPerSecond(universes: 0, fps: 44), 0)
        XCTAssertEqual(NetworkLoad.artNetBitsPerSecond(universes: 4, fps: -1), 0)
        XCTAssertEqual(NetworkLoad.text(bitsPerSecond: 12976128, linkMbit: 100), "12.98 Mbit/s (13.0% of link)")
        XCTAssertEqual(NetworkLoad.text(bitsPerSecond: 202752, linkMbit: 100), "0.20 Mbit/s (0.2% of link)")
        XCTAssertEqual(NetworkLoad.text(bitsPerSecond: 202752000, linkMbit: 100), "202.75 Mbit/s (202.8% of link) - too high")
        XCTAssertEqual(NetworkLoad.text(bitsPerSecond: 552960, linkMbit: 0), "0.55 Mbit/s")
    }
}
