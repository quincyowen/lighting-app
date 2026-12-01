import XCTest
@testable import LightEngine

final class CueStateTextTests: XCTestCase {
    func testText() {
        XCTAssertEqual(CueStateText.text(state: "running", progress: 0.456, wait: 0), "Running 46%")
        XCTAssertEqual(CueStateText.text(state: "running", progress: 3, wait: 0), "Running 100%")
        XCTAssertEqual(CueStateText.text(state: "waiting", progress: 0, wait: 2.04), "Waiting 2.0s")
        XCTAssertEqual(CueStateText.text(state: "waiting", progress: 0, wait: -1), "Waiting 0.0s")
        XCTAssertEqual(CueStateText.text(state: "done", progress: 1, wait: 0), "Done")
        XCTAssertEqual(CueStateText.text(state: "Running", progress: 0.5, wait: 0), "Idle")
        XCTAssertEqual(CueStateText.text(state: "", progress: 0, wait: 0), "Idle")
    }
}
