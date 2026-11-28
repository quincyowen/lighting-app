import XCTest
@testable import LightEngine

final class BatchRenameTests: XCTestCase {
    func testNames() {
        XCTAssertEqual(BatchRename.names(pattern: "Spot", start: 1, count: 3, pad: 2), ["Spot 01", "Spot 02", "Spot 03"])
        XCTAssertEqual(BatchRename.names(pattern: "Wash # L", start: 9, count: 2, pad: 0), ["Wash 9 L", "Wash 10 L"])
        XCTAssertEqual(BatchRename.names(pattern: "X", start: 1, count: 0, pad: 0), [])
        XCTAssertEqual(BatchRename.names(pattern: "#-#", start: 5, count: 1, pad: 3), ["005-005"])
    }
}
