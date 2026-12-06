import XCTest
@testable import LightEngine

final class KeyValueConfigTests: XCTestCase {
    func testParse() {
        let text = "# lighting\nport = 8721\nHost=127.0.0.1 # local\nname = \"Main  Hall \"\nbad line\nport=9000\n=x\n"
        let r = KeyValueConfig.parse(text)
        XCTAssertEqual(r.values, ["port": "9000", "host": "127.0.0.1", "name": "Main  Hall "])
        XCTAssertEqual(r.errors, ["line 5: missing =", "line 6: duplicate key port", "line 7: bad key"])
    }

    func testEdges() {
        let r = KeyValueConfig.parse("; c\r\nmode=a=b\r\nempty=\nsp ace=1\nq=\"\"\n")
        XCTAssertEqual(r.values, ["mode": "a=b", "empty": "", "q": ""])
        XCTAssertEqual(r.errors, ["line 4: bad key"])
        XCTAssertEqual(KeyValueConfig.parse(""), ConfigParse(values: [:], errors: []))
    }
}
