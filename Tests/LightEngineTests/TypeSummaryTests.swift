import XCTest
@testable import LightEngine

final class TypeSummaryTests: XCTestCase {
    func testSummary() {
        XCTAssertEqual(TypeSummary.summary(["Wash", "Spot", "Wash", "Par", "Spot", "Wash"]), "3 × Wash, 2 × Spot, 1 × Par")
        XCTAssertEqual(TypeSummary.summary(["B", "A"]), "1 × A, 1 × B")
        XCTAssertEqual(TypeSummary.summary(["spot", "Spot"]), "1 × Spot, 1 × spot")
        XCTAssertEqual(TypeSummary.summary([]), "No fixtures")
    }
}
