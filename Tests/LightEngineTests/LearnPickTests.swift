import XCTest
@testable import LightEngine

final class LearnPickTests: XCTestCase {
    private func e(_ s: String, _ t: Double) -> LearnEvent { LearnEvent(source: s, time: t) }

    func testMostFrequentWins() {
        let events = [e("/ping", 0), e("midi:cc:7", 1), e("/ping", 2), e("/fader/1", 3), e("/fader/1", 4), e("/ping", 5)]
        XCTAssertEqual(LearnPick.pick(events, ignoring: ["/ping"], window: nil), "/fader/1")
        XCTAssertEqual(LearnPick.pick(events, ignoring: [], window: nil), "/ping")
    }

    func testTiesAndWindow() {
        let events = [e("a", 0), e("b", 1), e("b", 2), e("a", 3)]
        XCTAssertEqual(LearnPick.pick(events, ignoring: [], window: nil), "a")
        XCTAssertEqual(LearnPick.pick(events, ignoring: [], window: 2), "b")
        XCTAssertEqual(LearnPick.pick(events, ignoring: [], window: 0), "a")
    }

    func testNothingLeft() {
        XCTAssertNil(LearnPick.pick([], ignoring: [], window: 1))
        XCTAssertNil(LearnPick.pick([e("/sys/x", 1)], ignoring: ["/sys"], window: nil))
    }
}
