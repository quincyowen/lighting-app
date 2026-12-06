import XCTest
@testable import LightEngine

final class NDCToScreenTests: XCTestCase {
    func testCorners() {
        XCTAssertEqual(NDCToScreen.screen(nx: -1, ny: 1, width: 200, height: 100), [0, 0])
        XCTAssertEqual(NDCToScreen.screen(nx: 1, ny: -1, width: 200, height: 100), [200, 100])
        XCTAssertEqual(NDCToScreen.screen(nx: 0, ny: 0, width: 200, height: 100), [100, 50])
        XCTAssertEqual(NDCToScreen.screen(nx: -0.5, ny: 0.5, width: 200, height: 100), [50, 25])
    }

    func testBadSize() {
        XCTAssertNil(NDCToScreen.screen(nx: 0, ny: 0, width: 0, height: 100))
        XCTAssertNil(NDCToScreen.screen(nx: 0, ny: 0, width: 100, height: 0))
    }
}
