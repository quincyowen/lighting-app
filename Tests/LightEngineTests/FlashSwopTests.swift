import XCTest
@testable import LightEngine

final class FlashSwopTests: XCTestCase {
    func testFlash() {
        XCTAssertEqual(FlashSwop.masters(levels: [0, 0.5, 0.8], flash: [0, 2], swop: [], flashLevel: 1), [1, 0.5, 1])
        XCTAssertEqual(FlashSwop.masters(levels: [0, 0.5, 0.8], flash: [1, 2], swop: [], flashLevel: 0.6), [0, 0.6, 0.8])
        XCTAssertEqual(FlashSwop.masters(levels: [2, -1], flash: [], swop: [], flashLevel: 1), [1, 0])
    }

    func testSwop() {
        XCTAssertEqual(FlashSwop.masters(levels: [0.3, 0.5, 0.8], flash: [2], swop: [1], flashLevel: 1), [0, 1, 0])
        XCTAssertEqual(FlashSwop.masters(levels: [0.3, 0.5, 0.8], flash: [], swop: [0, 2], flashLevel: 3), [1, 0, 1])
        XCTAssertEqual(FlashSwop.masters(levels: [0.3, 0.5], flash: [0], swop: [7, -1], flashLevel: 1), [1, 0.5])
        XCTAssertEqual(FlashSwop.masters(levels: [], flash: [0], swop: [0], flashLevel: 1), [])
    }
}
