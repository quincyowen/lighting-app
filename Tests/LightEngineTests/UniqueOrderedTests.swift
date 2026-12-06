import XCTest
@testable import LightEngine

final class UniqueOrderedTests: XCTestCase {
func testUnique() {
        XCTAssertEqual(UniqueOrdered.unique([3, 1, 3, 2, 1]), [3, 1, 2])
        XCTAssertEqual(UniqueOrdered.unique(["a", "A", "a"]), ["a", "A"])
        XCTAssertEqual(UniqueOrdered.unique([Int]()), [])
    }

    func testDuplicates() {
        XCTAssertEqual(UniqueOrdered.duplicates([3, 1, 3, 2, 1, 3]), [3, 1])
        XCTAssertEqual(UniqueOrdered.duplicates([1, 2, 3]), [])
        XCTAssertEqual(UniqueOrdered.duplicates(["x", "y", "y", "x", "x"]), ["x", "y"])
    }
}
