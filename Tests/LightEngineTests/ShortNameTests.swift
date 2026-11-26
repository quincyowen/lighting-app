import XCTest
@testable import LightEngine

final class ShortNameTests: XCTestCase {
    func testIncrement() {
        XCTAssertEqual(PatchMath.incrementShortName("MH6", by: 1), "MH7")
        XCTAssertEqual(PatchMath.incrementShortName("MH9", by: 1), "MH10")
        XCTAssertEqual(PatchMath.incrementShortName("MH10", by: -1), "MH9")
        XCTAssertEqual(PatchMath.incrementShortName("MH1", by: -1), "MH1")
        XCTAssertEqual(PatchMath.incrementShortName("Wash", by: 1), "Was1")
        XCTAssertEqual(PatchMath.incrementShortName("PAR99", by: 1), "P100")
        XCTAssertEqual(PatchMath.incrementShortName("MH", by: 1), "MH1")
        XCTAssertEqual(PatchMath.incrementShortName("", by: 1), "1")
    }

    func testConsecutive() {
        XCTAssertEqual(PatchMath.consecutiveNames(start: "MH6", count: 4), ["MH6", "MH7", "MH8", "MH9"])
        XCTAssertEqual(PatchMath.consecutiveNames(start: "Wash", count: 2), ["Wash", "Was1"])
        XCTAssertEqual(PatchMath.consecutiveNames(start: "MH6", count: 0), [])
    }
}