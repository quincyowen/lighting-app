import XCTest
@testable import LightEngine

final class FileExtensionTests: XCTestCase {
    func testEnsure() {
        XCTAssertEqual(FileExtension.ensure("Sunday", ext: "lkshow"), "Sunday.lkshow")
        XCTAssertEqual(FileExtension.ensure("Sunday.LKSHOW", ext: ".lkshow"), "Sunday.LKSHOW")
        XCTAssertEqual(FileExtension.ensure("a.json", ext: "lkshow"), "a.json.lkshow")
        XCTAssertEqual(FileExtension.ensure("  ", ext: "lkshow"), "Untitled.lkshow")
        XCTAssertEqual(FileExtension.ensure(" Easter ", ext: "show"), "Easter.show")
    }

    func testBase() {
        XCTAssertEqual(FileExtension.base("Show.v2.lkshow"), "Show.v2")
        XCTAssertEqual(FileExtension.base(".hidden"), ".hidden")
        XCTAssertEqual(FileExtension.base("plain"), "plain")
    }
}
