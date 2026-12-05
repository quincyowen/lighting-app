import XCTest
@testable import LightEngine

final class PaletteStageTests: XCTestCase {
    func testBoostsMutedColors() {
        XCTAssertEqual(PaletteStage.boost(["#203040"]), ["#66B3FF"])
        XCTAssertEqual(PaletteStage.boost(["#400000", "#800000"]), ["#FF0000"])
        XCTAssertEqual(PaletteStage.boost(["#203040"], minSaturation: 1), ["#0080FF"])
        XCTAssertEqual(PaletteStage.boost(["#00ff00", "#0000ff"]), ["#00FF00", "#0000FF"])
    }

    func testGreysAndInvalid() {
        XCTAssertEqual(PaletteStage.boost(["#808080", "#ff0000"]), ["#FF0000"])
        XCTAssertEqual(PaletteStage.boost(["#333333", "#eeeeee"]), ["#FFFFFF"])
        XCTAssertEqual(PaletteStage.boost(["x"]), [])
        XCTAssertEqual(PaletteStage.boost([]), [])
    }
}
