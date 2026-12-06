import XCTest
@testable import LightEngine

final class ShutterLabelTests: XCTestCase {
func testNamesAndKeys() {
        XCTAssertEqual(ShutterMap.State.allCases.map(ShutterLabel.name), ["Closed", "Open", "Strobe", "Pulse"])
        XCTAssertEqual(ShutterMap.State.allCases.map(ShutterLabel.key), ["C", "O", "S", "P"])
    }

    func testParse() {
        XCTAssertEqual(ShutterLabel.parse(" strobe "), .strobe)
        XCTAssertEqual(ShutterLabel.parse("P"), .pulse)
        XCTAssertEqual(ShutterLabel.parse("c"), .closed)
        XCTAssertNil(ShutterLabel.parse("x"))
        XCTAssertNil(ShutterLabel.parse(""))
        for s in ShutterMap.State.allCases { XCTAssertEqual(ShutterLabel.parse(ShutterLabel.name(s)), s) }
    }
}
