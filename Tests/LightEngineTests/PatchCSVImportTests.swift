import XCTest
@testable import LightEngine

final class PatchCSVImportTests: XCTestCase {
    func testExportedSheet() {
        let r = PatchCSVImport.parse([
            ["Name", "Type", "Mode", "Universe", "Address", "Footprint", "DMX"],
            ["Wash 1", "Aura", "Std", "1", "1", "14", "1-14"],
            ["", "", "", "", ""],
            [" Spot 1 ", "MAC Encore", "", "", "101"],
            ["Spot 2", "MAC Encore"],
        ])
        XCTAssertEqual(r.rows, [
            .init(name: "Wash 1", type: "Aura", mode: "Std", universe: 1, address: 1, line: 2),
            .init(name: "Spot 1", type: "MAC Encore", mode: "", universe: 1, address: 101, line: 4),
        ])
        XCTAssertEqual(r.errors, ["line 5: bad address ''"])
    }

    func testAliasesAndErrors() {
        let r = PatchCSVImport.parse([
            [" LABEL", "Fixture Type", "Univ", "DMX Address"],
            ["A", "Par", "2", "512"],
            ["", "Par", "x", "0"],
            ["B", "", "1", "1"],
            ["C", "Par", "0", "5"],
            ["D", "Par", "1", "513"],
        ])
        XCTAssertEqual(r.rows, [.init(name: "A", type: "Par", mode: "", universe: 2, address: 512, line: 2)])
        XCTAssertEqual(r.errors, ["line 3: missing name", "line 4: missing type", "line 5: bad universe '0'", "line 6: bad address '513'"])
    }

    func testMissingColumns() {
        XCTAssertEqual(PatchCSVImport.parse([["Name", "Universe"]]).errors, ["missing column: type", "missing column: address"])
        XCTAssertEqual(PatchCSVImport.parse([]).errors, ["missing column: name", "missing column: type", "missing column: address"])
    }
}
