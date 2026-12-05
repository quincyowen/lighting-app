import XCTest
@testable import LightEngine

final class FixtureTypeLookupTests: XCTestCase {
    private let types = [
        FixtureType(id: "par-rgb", name: "Par RGB", modes: []),
        FixtureType(id: "par-rgbw", name: "Par RGBW", modes: []),
        FixtureType(id: "mh-wash", name: "Moving Wash", manufacturer: "Chauvet", modes: []),
        FixtureType(id: "bar-a", name: "LED Bar", modes: []),
        FixtureType(id: "bar-b", name: "LED Bar", modes: []),
    ]

    func testFindByIdNameAndMaker() {
        XCTAssertEqual(FixtureTypeLookup.find("par-rgbw", in: types)?.id, "par-rgbw")
        XCTAssertEqual(FixtureTypeLookup.find("  Par RGB ", in: types)?.id, "par-rgb")
        XCTAssertEqual(FixtureTypeLookup.find("PARRGBW", in: types)?.id, "par-rgbw")
        XCTAssertEqual(FixtureTypeLookup.find("chauvet moving wash", in: types)?.id, "mh-wash")
    }

    func testFindRejectsAmbiguousAndUnknown() {
        XCTAssertNil(FixtureTypeLookup.find("led bar", in: types))
        XCTAssertNil(FixtureTypeLookup.find("", in: types))
        XCTAssertNil(FixtureTypeLookup.find("strobe", in: types))
    }

    func testSearchAndKey() {
        XCTAssertEqual(FixtureTypeLookup.search("par", in: types).map(\.id), ["par-rgb", "par-rgbw"])
        XCTAssertEqual(FixtureTypeLookup.search("wash", in: types).map(\.id), ["mh-wash"])
        XCTAssertEqual(FixtureTypeLookup.search("  ", in: types).count, 0)
        XCTAssertEqual(FixtureTypeLookup.key("Mac_Aura-XB 2.0"), "macauraxb20")
    }
}
