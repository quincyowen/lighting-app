import XCTest
@testable import LightEngine

final class SACNDiscoveryPagesTests: XCTestCase {
    func testPages() {
        XCTAssertEqual(SACNDiscoveryPages.pages(universeCount: 1), 1)
        XCTAssertEqual(SACNDiscoveryPages.pages(universeCount: 512), 1)
        XCTAssertEqual(SACNDiscoveryPages.pages(universeCount: 513), 2)
        XCTAssertEqual(SACNDiscoveryPages.pages(universeCount: 1500), 3)
    }

    func testEmpty() {
        XCTAssertEqual(SACNDiscoveryPages.pages(universeCount: 0), 1)
        XCTAssertEqual(SACNDiscoveryPages.pages(universeCount: -3), 1)
    }
}
