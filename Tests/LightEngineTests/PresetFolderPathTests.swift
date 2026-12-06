import XCTest
@testable import LightEngine

final class PresetFolderPathTests: XCTestCase {
func testSplitJoinNormalize() {
        XCTAssertEqual(PresetFolderPath.split(" Warm / Reds//Deep "), ["Warm", "Reds", "Deep"])
        XCTAssertEqual(PresetFolderPath.split(""), [])
        XCTAssertEqual(PresetFolderPath.join(["a", " ", " b "]), "a/b")
        XCTAssertEqual(PresetFolderPath.normalize("/Warm/ Reds/"), "Warm/Reds")
    }

    func testParentDepthInside() {
        XCTAssertEqual(PresetFolderPath.parent("A/B/C"), "A/B")
        XCTAssertNil(PresetFolderPath.parent("A"))
        XCTAssertNil(PresetFolderPath.parent(""))
        XCTAssertEqual(PresetFolderPath.depth("A/B/C"), 3)
        XCTAssertTrue(PresetFolderPath.isInside("A/B/C", folder: "A/B"))
        XCTAssertTrue(PresetFolderPath.isInside("A/B", folder: "A/B"))
        XCTAssertTrue(PresetFolderPath.isInside("A/B", folder: ""))
        XCTAssertFalse(PresetFolderPath.isInside("A/B", folder: "A/B/C"))
        XCTAssertFalse(PresetFolderPath.isInside("AB/C", folder: "A"))
    }
}
