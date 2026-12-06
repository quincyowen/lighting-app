import XCTest
@testable import LightEngine

final class EnsureExtensionTests: XCTestCase {
    func testAdds() {
        XCTAssertEqual(EnsureExtension.ensure("Sunday", ext: "lightshow"), "Sunday.lightshow")
        XCTAssertEqual(EnsureExtension.ensure("Sunday.json", ext: "lightshow"), "Sunday.json.lightshow")
        XCTAssertEqual(EnsureExtension.ensure("  ", ext: "json"), "untitled.json")
    }

    func testKeeps() {
        XCTAssertEqual(EnsureExtension.ensure("Easter.LIGHTSHOW", ext: "lightshow"), "Easter.LIGHTSHOW")
        XCTAssertEqual(EnsureExtension.ensure(" a.json ", ext: "json"), "a.json")
    }
}
