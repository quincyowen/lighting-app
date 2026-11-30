import XCTest
@testable import LightEngine

final class SelectionSummaryTests: XCTestCase {
    func testSummary() {
        XCTAssertEqual(SelectionSummary.summary(["Spot 1", "Spot 2", "Spot 3", "Wash 2", "Spot 6", "Haze"]), "Spot 1–3, Spot 6, Wash 2, Haze")
        XCTAssertEqual(SelectionSummary.summary(["Par 10", "Par 9", "Par 9"]), "Par 9–10")
        XCTAssertEqual(SelectionSummary.summary(["Haze", "Par 1", "Haze"]), "Haze, Par 1")
        XCTAssertEqual(SelectionSummary.summary(["1", "2", "4"]), "1–2, 4")
        XCTAssertEqual(SelectionSummary.summary(["LED1", "LED 2"]), "LED1, LED 2")
        XCTAssertEqual(SelectionSummary.summary([]), "Nothing selected")
    }
}
