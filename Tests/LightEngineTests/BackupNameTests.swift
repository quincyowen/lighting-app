import XCTest
@testable import LightEngine

final class BackupNameTests: XCTestCase {
    func testName() {
        XCTAssertEqual(BackupName.name(base: "Sunday", date: "2026-11-27", existing: [], ext: "lightshow"), "Sunday 2026-11-27.lightshow")
        XCTAssertEqual(BackupName.name(base: "Sunday", date: "2026-11-27", existing: ["Sunday 2026-11-27.lightshow"], ext: "lightshow"), "Sunday 2026-11-27 (2).lightshow")
        XCTAssertEqual(BackupName.name(base: "Sunday", date: "2026-11-27", existing: ["Sunday 2026-11-27.lightshow", "Sunday 2026-11-27 (2).lightshow"], ext: "lightshow"), "Sunday 2026-11-27 (3).lightshow")
    }
}
