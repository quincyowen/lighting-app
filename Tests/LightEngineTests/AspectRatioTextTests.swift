import XCTest
@testable import LightEngine

final class AspectRatioTextTests: XCTestCase {
    func testGcd() {
        XCTAssertEqual(AspectRatioText.gcd(1920, 1080), 120)
        XCTAssertEqual(AspectRatioText.gcd(-12, 18), 6)
        XCTAssertEqual(AspectRatioText.gcd(7, 0), 7)
        XCTAssertEqual(AspectRatioText.gcd(0, 0), 0)
    }

    func testText() {
        XCTAssertEqual(AspectRatioText.text(width: 1920, height: 1080), "16:9")
        XCTAssertEqual(AspectRatioText.text(width: 1280, height: 1024), "5:4")
        XCTAssertEqual(AspectRatioText.text(width: 1366, height: 768), "683:384")
        XCTAssertEqual(AspectRatioText.text(width: 1080, height: 1920), "9:16")
        XCTAssertEqual(AspectRatioText.text(width: 0, height: 1080), "--")
    }
}
