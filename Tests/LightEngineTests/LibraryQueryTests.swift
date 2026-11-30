import XCTest
@testable import LightEngine

final class LibraryQueryTests: XCTestCase {
    private let entries = [
        LibraryEntry(manufacturer: "Martin", model: "MAC Aura XB"),
        LibraryEntry(manufacturer: "Chauvet", model: "Rogue R2X Spot"),
        LibraryEntry(manufacturer: "ADJ", model: "Hydro Spot-1"),
        LibraryEntry(manufacturer: "Chauvet", model: "Intimidator Spot 360"),
        LibraryEntry(manufacturer: "Elation", model: "Fuze Wash"),
    ]

    func testAllTokensMustMatch() {
        XCTAssertEqual(LibraryQuery.search(entries, query: "chauvet spot").map(\.model), ["Intimidator Spot 360", "Rogue R2X Spot"])
        XCTAssertEqual(LibraryQuery.search(entries, query: "aura wash"), [])
    }

    func testWordStartsRankHigher() {
        XCTAssertEqual(LibraryQuery.search(entries, query: "spot").map(\.model), ["Hydro Spot-1", "Intimidator Spot 360", "Rogue R2X Spot"])
        XCTAssertEqual(LibraryQuery.search(entries, query: "ura").map(\.model), ["MAC Aura XB"])
        XCTAssertEqual(LibraryQuery.search(entries, query: "x").map(\.model), ["MAC Aura XB", "Rogue R2X Spot"])
    }

    func testEmptyQuery() {
        XCTAssertEqual(LibraryQuery.search(entries, query: "   "), entries)
    }
}
