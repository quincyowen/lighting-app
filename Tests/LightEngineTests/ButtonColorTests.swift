import XCTest
@testable import LightEngine

final class ButtonColorTests: XCTestCase {
    func testAutomaticColor() {
        XCTAssertEqual(ButtonColorMath.automaticColor(["a": ["red": 1, "green": 0, "blue": 0]]), "ff0000")
        XCTAssertEqual(ButtonColorMath.automaticColor(["a": ["red": 1], "b": ["blue": 1]]), "ff00ff")
        XCTAssertEqual(ButtonColorMath.automaticColor(["a": ["red": 0.2, "green": 0.1, "dimmer": 1]]), "ff8000")
        XCTAssertEqual(ButtonColorMath.automaticColor(["a": ["red": 0.5, "green": 0.5, "blue": 0.5], "b": ["dimmer": 1]]), "ffffff")
        XCTAssertNil(ButtonColorMath.automaticColor(["a": ["dimmer": 1]]))
        XCTAssertNil(ButtonColorMath.automaticColor(["a": ["red": 0, "green": 0, "blue": 0]]))
        XCTAssertNil(ButtonColorMath.automaticColor([:]))
    }
}