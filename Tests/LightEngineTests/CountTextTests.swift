import XCTest
@testable import LightEngine

final class CountTextTests: XCTestCase {
    func testCount() {
        XCTAssertEqual(CountText.count(1, "fixture"), "1 fixture")
        XCTAssertEqual(CountText.count(0, "fixture"), "0 fixtures")
        XCTAssertEqual(CountText.count(3, "cue"), "3 cues")
        XCTAssertEqual(CountText.count(2, "universe"), "2 universes")
        XCTAssertEqual(CountText.count(2, "matrix", plural: "matrices"), "2 matrices")
    }

    func testList() {
        XCTAssertEqual(CountText.list([]), "")
        XCTAssertEqual(CountText.list(["Wash"]), "Wash")
        XCTAssertEqual(CountText.list(["Wash", "Spot"]), "Wash and Spot")
        XCTAssertEqual(CountText.list(["Wash", "Spot", "Par"]), "Wash, Spot and Par")
    }
}
