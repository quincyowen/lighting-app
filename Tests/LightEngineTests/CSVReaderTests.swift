import XCTest
@testable import LightEngine

final class CSVReaderTests: XCTestCase {
    func testBasic() {
        XCTAssertEqual(CSVReader.rows("Name,Universe\nWash 1,1\r\nWash 2,2\n"), [["Name", "Universe"], ["Wash 1", "1"], ["Wash 2", "2"]])
        XCTAssertEqual(CSVReader.rows("\u{FEFF}a,,c\r\n\r\n\nd"), [["a", "", "c"], ["d"]])
        XCTAssertEqual(CSVReader.rows(""), [])
        XCTAssertEqual(CSVReader.rows("a;b", separator: ";"), [["a", "b"]])
    }

    func testQuoted() {
        XCTAssertEqual(CSVReader.rows("\"Front, \"\"warm\"\"\",2\n\"line\none\",x"), [["Front, \"warm\"", "2"], ["line\none", "x"]])
        XCTAssertEqual(CSVReader.rows("\"a\"b,c"), [["ab", "c"]])
        XCTAssertEqual(CSVReader.rows("x,\"\"\n\"\""), [["x", ""], [""]])
        XCTAssertEqual(CSVReader.rows("a,\"b\r\nc\""), [["a", "b\r\nc"]])
    }
}
