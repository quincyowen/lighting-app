import XCTest
@testable import LightEngine

final class NaturalOrderTests: XCTestCase {
    func testLess() {
        XCTAssertTrue(NaturalOrder.less("Spot 2", "Spot 10"))
        XCTAssertFalse(NaturalOrder.less("Spot 10", "Spot 2"))
        XCTAssertTrue(NaturalOrder.less("spot 3", "Spot 20"))
        XCTAssertFalse(NaturalOrder.less("Wash", "Spot"))
        XCTAssertTrue(NaturalOrder.less("Spot", "Spot 1"))
        XCTAssertTrue(NaturalOrder.less("1", "A"))
        XCTAssertFalse(NaturalOrder.less("A10", "A9"))
        XCTAssertTrue(NaturalOrder.less("Spot 01", "Spot 1"))
        XCTAssertFalse(NaturalOrder.less("", ""))
        XCTAssertTrue(NaturalOrder.less("", "a"))
    }

    func testSorted() {
        XCTAssertEqual(NaturalOrder.sorted(["Spot 10", "spot 2", "Wash 1", "Spot 1"]), ["Spot 1", "spot 2", "Spot 10", "Wash 1"])
        XCTAssertEqual(NaturalOrder.sorted(["Cue 1.10", "Cue 1.9", "Cue 1.2"]), ["Cue 1.2", "Cue 1.9", "Cue 1.10"])
    }
}
