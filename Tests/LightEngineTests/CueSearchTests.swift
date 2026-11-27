import XCTest
@testable import LightEngine

final class CueSearchTests: XCTestCase {
    let ids = ["c1", "c2", "c3", "c4"]
    let numbers = ["1", "2", "2.5", "10"]
    let names = ["Walk In", "Worship 1", "Worship 2", "Sermon"]

    func testNumberThenName() {
        XCTAssertEqual(CueSearch.matches("2", ids: ids, numbers: numbers, names: names), ["c2", "c3"])
        XCTAssertEqual(CueSearch.matches("1", ids: ids, numbers: numbers, names: names), ["c1", "c2"])
        XCTAssertEqual(CueSearch.matches("2.5", ids: ids, numbers: numbers, names: names), ["c3"])
    }

    func testNames() {
        XCTAssertEqual(CueSearch.matches("worship", ids: ids, numbers: numbers, names: names), ["c2", "c3"])
        XCTAssertEqual(CueSearch.matches(" sermon ", ids: ids, numbers: numbers, names: names), ["c4"])
        XCTAssertEqual(CueSearch.matches("", ids: ids, numbers: numbers, names: names), [])
        XCTAssertEqual(CueSearch.matches("zz", ids: ids, numbers: numbers, names: names), [])
    }
}
