import XCTest
@testable import LightEngine

final class TextTableTests: XCTestCase {
    func testRender() {
        let t = TextTable.render(header: ["ID", "Name", "Ch"], rows: [["1", "Front Wash", "16"], ["12", "Spot", "8"]], maxWidth: 20)
        XCTAssertEqual(t, "ID  Name        Ch\n--  ----------  --\n 1  Front Wash  16\n12  Spot         8")
    }

    func testCutAndPad() {
        let t = TextTable.render(header: ["Name", "Note"], rows: [["Front Wash"], ["Spot", "x"]], maxWidth: 5)
        XCTAssertEqual(t, "Name   Note\n-----  ----\nFron\u{2026}\nSpot   x")
        XCTAssertEqual(TextTable.render(header: ["A"], rows: [], maxWidth: 9), "A\n-")
    }
}
