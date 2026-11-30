import XCTest
@testable import LightEngine

final class DuplicateNamesTests: XCTestCase {
    func testDuplicates() {
        XCTAssertEqual(DuplicateNames.duplicates(["Wash 1", "wash 1 ", "Spot", "SPOT", "Par", "", " ", ""]), ["spot", "wash 1"])
        XCTAssertEqual(DuplicateNames.duplicates(["a", "b"]), [])
    }

    func testIsUnique() {
        XCTAssertTrue(DuplicateNames.isUnique("Beam", in: ["Wash", "Spot"]))
        XCTAssertFalse(DuplicateNames.isUnique(" spot", in: ["Wash", "Spot"]))
        XCTAssertFalse(DuplicateNames.isUnique("  ", in: []))
    }
}
