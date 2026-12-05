import XCTest
@testable import LightEngine

final class SetlistParserTests: XCTestCase {
    func testMixedFormats() {
        let text = "1. Gratitude - Brandon Lake (G)\n2) Goodness of God\n- Raise a Hallelujah [Live]\n\nWorship Set:\n10,000 Reasons (Bless the Lord)"
        XCTAssertEqual(SetlistParser.titles(text), ["Gratitude", "Goodness of God", "Raise a Hallelujah", "10,000 Reasons"])
    }

    func testCommentsBulletsAndDashes() {
        XCTAssertEqual(SetlistParser.titles("# notes\n// skip\n  3: Holy Forever  \n* Way Maker – Sinach"), ["Holy Forever", "Way Maker"])
        XCTAssertEqual(SetlistParser.titles("• Song [Live] (A)"), ["Song"])
    }

    func testEmptyInput() {
        XCTAssertEqual(SetlistParser.titles(""), [])
        XCTAssertEqual(SetlistParser.titles("   \n\n"), [])
        XCTAssertEqual(SetlistParser.titles("4. \n(G)"), [])
    }
}
