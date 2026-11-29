import XCTest
@testable import LightEngine

final class ByteSizeTests: XCTestCase {
    func testFormat() {
        XCTAssertEqual(ByteSize.format(0), "0 B")
        XCTAssertEqual(ByteSize.format(-5), "0 B")
        XCTAssertEqual(ByteSize.format(999), "999 B")
        XCTAssertEqual(ByteSize.format(1000), "1.0 KB")
        XCTAssertEqual(ByteSize.format(1500), "1.5 KB")
        XCTAssertEqual(ByteSize.format(25_400), "25 KB")
        XCTAssertEqual(ByteSize.format(3_200_000), "3.2 MB")
        XCTAssertEqual(ByteSize.format(750_000_000), "750 MB")
        XCTAssertEqual(ByteSize.format(2_000_000_000_000_000), "2000 TB")
    }
}
