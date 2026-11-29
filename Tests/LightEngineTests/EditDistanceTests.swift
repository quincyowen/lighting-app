import XCTest
@testable import LightEngine

final class EditDistanceTests: XCTestCase {
    func testDistance() {
        XCTAssertEqual(EditDistance.distance("kitten", "sitting"), 3)
        XCTAssertEqual(EditDistance.distance("", "abc"), 3)
        XCTAssertEqual(EditDistance.distance("wash", "wash"), 0)
        XCTAssertEqual(EditDistance.distance("Wash", "wash"), 1)
    }

    func testClosest() {
        let names = ["Wash 1", "Wash 2", "Spot 1"]
        XCTAssertEqual(EditDistance.closest(to: "wsh 1", in: names), "Wash 1")
        XCTAssertEqual(EditDistance.closest(to: "SPOT 1", in: names), "Spot 1")
        XCTAssertEqual(EditDistance.closest(to: "wash", in: names), "Wash 1")
        XCTAssertNil(EditDistance.closest(to: "zzz", in: names))
    }
}
