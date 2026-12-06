import XCTest
@testable import LightEngine

final class FadeTimeStepsTests: XCTestCase {
func testNextAndPrevious() {
        XCTAssertEqual(FadeTimeSteps.next(after: 0), 0.5)
        XCTAssertEqual(FadeTimeSteps.next(after: 2.5), 3)
        XCTAssertEqual(FadeTimeSteps.next(after: 60), 60)
        XCTAssertEqual(FadeTimeSteps.previous(before: 3), 2)
        XCTAssertEqual(FadeTimeSteps.previous(before: 0.7), 0.5)
        XCTAssertEqual(FadeTimeSteps.previous(before: 0), 0)
    }

    func testNearest() {
        XCTAssertEqual(FadeTimeSteps.nearest(to: 4), 3)
        XCTAssertEqual(FadeTimeSteps.nearest(to: 7), 5)
        XCTAssertEqual(FadeTimeSteps.nearest(to: 100), 60)
        XCTAssertEqual(FadeTimeSteps.nearest(to: -5), 0)
        XCTAssertEqual(FadeTimeSteps.nearest(to: 12.5), 10)
    }
}
