import XCTest
@testable import LightEngine

final class PreheatTests: XCTestCase {
    func testOutput() {
        XCTAssertEqual(Preheat.output(level: 0, preheat: 0.05, enabled: true), 0.05)
        XCTAssertEqual(Preheat.output(level: 0.5, preheat: 0.05, enabled: true), 0.5)
        XCTAssertEqual(Preheat.output(level: 0, preheat: 0.05, enabled: false), 0)
        XCTAssertEqual(Preheat.output(level: 2, preheat: 0.05, enabled: false), 1)
        XCTAssertEqual(Preheat.output(level: -1, preheat: 3, enabled: true), 1)
        XCTAssertEqual(Preheat.output(level: 0.02, preheat: -1, enabled: true), 0.02)
    }
}
