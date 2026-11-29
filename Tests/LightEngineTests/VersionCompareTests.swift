import XCTest
@testable import LightEngine

final class VersionCompareTests: XCTestCase {
    func testCompare() {
        XCTAssertEqual(VersionCompare.compare("1.10", "1.9"), 1)
        XCTAssertEqual(VersionCompare.compare("1.2", "1.2.0"), 0)
        XCTAssertEqual(VersionCompare.compare("2", "10"), -1)
        XCTAssertEqual(VersionCompare.compare("1.a", "1.0"), 0)
        XCTAssertEqual(VersionCompare.compare("", "0"), 0)
        XCTAssertEqual(VersionCompare.compare("3.0.1", "3"), 1)
    }
}
