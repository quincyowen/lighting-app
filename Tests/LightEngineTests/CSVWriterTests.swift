import XCTest
@testable import LightEngine

final class CSVWriterTests: XCTestCase {
    func testField() {
        XCTAssertEqual(CSVWriter.field("Spot"), "Spot")
        XCTAssertEqual(CSVWriter.field("a,b"), "\"a,b\"")
        XCTAssertEqual(CSVWriter.field("say \"hi\""), "\"say \"\"hi\"\"\"")
        XCTAssertEqual(CSVWriter.field(" pad"), "\" pad\"")
        XCTAssertEqual(CSVWriter.field("two\nlines"), "\"two\nlines\"")
        XCTAssertEqual(CSVWriter.field(""), "")
    }

    func testLineAndDocument() {
        XCTAssertEqual(CSVWriter.line(["1", "Wash, left", "2.001"]), "1,\"Wash, left\",2.001")
        XCTAssertEqual(CSVWriter.document([["a", "b"], ["c", "d"]]), "a,b\nc,d\n")
        XCTAssertEqual(CSVWriter.document([]), "")
    }
}
