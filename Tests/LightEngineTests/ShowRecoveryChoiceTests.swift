import XCTest
@testable import LightEngine

final class ShowRecoveryChoiceTests: XCTestCase {
    func testWithSavedFile() {
        XCTAssertEqual(ShowRecoveryChoice.choose(savedAt: 100, autosaveAt: 200, autosaveBytes: 10), .offerAutosave)
        XCTAssertEqual(ShowRecoveryChoice.choose(savedAt: 100, autosaveAt: 100.5, autosaveBytes: 10), .openSaved)
        XCTAssertEqual(ShowRecoveryChoice.choose(savedAt: 100, autosaveAt: 200, autosaveBytes: 0), .openSaved)
        XCTAssertEqual(ShowRecoveryChoice.choose(savedAt: 100, autosaveAt: nil, autosaveBytes: 10), .openSaved)
        XCTAssertEqual(ShowRecoveryChoice.choose(savedAt: 300, autosaveAt: 200, autosaveBytes: 10), .openSaved)
    }

    func testWithoutSavedFile() {
        XCTAssertEqual(ShowRecoveryChoice.choose(savedAt: nil, autosaveAt: 50, autosaveBytes: 10), .openAutosave)
        XCTAssertEqual(ShowRecoveryChoice.choose(savedAt: nil, autosaveAt: 50, autosaveBytes: 0), .nothing)
        XCTAssertEqual(ShowRecoveryChoice.choose(savedAt: nil, autosaveAt: nil, autosaveBytes: 0), .nothing)
    }
}
