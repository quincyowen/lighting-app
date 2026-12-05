import XCTest
@testable import LightEngine

final class PlotStorageTests: XCTestCase {
    func testUnplacedListsMissingPositions() {
        var show = MCPRig.show()
        show.fixtures[0].stageX = 0.2
        show.fixtures[0].stageY = 0.8
        show.fixtures[1].stageX = 0.4
        XCTAssertEqual(PlotStorage.unplaced(show).map(\.id), ["w2", "m1", "m2", "hz"])
    }

    func testStoreAndPlace() throws {
        var show = try PlotStorage.place("w1", x: 1.5, y: -0.2, in: MCPRig.show())
        XCTAssertEqual(show.fixtures[0].stageX, 1)
        XCTAssertEqual(show.fixtures[0].stageY, 0)
        show = try PlotStorage.place("m1", x: 0.3, y: 0.6, in: show)
        XCTAssertEqual(PlotStorage.unplaced(show).map(\.id), ["w2", "m2", "hz"])
        show = PlotStorage.store(["w1", "nope"], in: show)
        XCTAssertNil(show.fixtures[0].stageX)
        XCTAssertNil(show.fixtures[0].stageY)
        XCTAssertEqual(show.fixtures[2].stageX, 0.3)
        XCTAssertEqual(PlotStorage.unplaced(show).map(\.id), ["w1", "w2", "m2", "hz"])
    }

    func testPlaceUnknownThrows() {
        XCTAssertThrowsError(try PlotStorage.place("zz", x: 0.5, y: 0.5, in: MCPRig.show()))
    }
}
