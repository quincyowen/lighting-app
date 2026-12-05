import XCTest
@testable import LightEngine

final class FixtureStorageTests: XCTestCase {
    func testOldShowWithoutTheFlagStaysOnThePlot() throws {
        let data = #"{"id":"old","type":"t","mode":"m","universe":1,"address":1,"stageX":0.2}"#.data(using: .utf8)!
        let fixture = try JSONDecoder().decode(Fixture.self, from: data)
        XCTAssertFalse(fixture.inStorage)
        XCTAssertEqual(fixture.number, 0)
        XCTAssertEqual(fixture.address, 1)
        let again = try JSONDecoder().decode(Fixture.self, from: JSONEncoder().encode(fixture))
        XCTAssertEqual(again, fixture)
    }

    func testStorageLayerMigratesAndAnExplicitFlagWins() throws {
        let parked = #"{"id":"a","type":"t","mode":"m","universe":2,"address":10,"layerID":"storage"}"#.data(using: .utf8)!
        let fixture = try JSONDecoder().decode(Fixture.self, from: parked)
        XCTAssertTrue(fixture.inStorage)
        XCTAssertEqual(fixture.universe, 2)
        XCTAssertEqual(fixture.address, 10)
        XCTAssertTrue(fixture.isParked)

        let explicit = #"{"id":"a","type":"t","mode":"m","universe":2,"address":10,"layerID":"storage","inStorage":false}"#.data(using: .utf8)!
        let kept = try JSONDecoder().decode(Fixture.self, from: explicit)
        XCTAssertFalse(kept.inStorage)
        XCTAssertTrue(kept.isParked)

        var fresh = Fixture(id: "a", typeID: "t", modeID: "m", universe: 2, address: 10, inStorage: true, number: 7)
        let round = try JSONDecoder().decode(Fixture.self, from: JSONEncoder().encode(fresh))
        XCTAssertEqual(round.inStorage, true)
        XCTAssertEqual(round.number, 7)
        XCTAssertEqual(round.address, 10)
        fresh.inStorage = false
        fresh.number = 0
        let encoded = try JSONSerialization.jsonObject(with: JSONEncoder().encode(fresh)) as! [String: Any]
        XCTAssertNil(encoded["inStorage"])
        XCTAssertNil(encoded["number"])
    }

    func testParkKeepsThePatchAndDropReturnsToThePlot() throws {
        var show = MCPRig.show()
        let address = show.fixtures[0].address
        let universe = show.fixtures[0].universe
        show.fixtures[0].stageX = 0.2
        show.fixtures[0].stageY = 0.4
        show = PlotStorage.park(["w1", "missing"], in: show)
        XCTAssertTrue(show.fixtures[0].inStorage)
        XCTAssertEqual(show.fixtures[0].address, address)
        XCTAssertEqual(show.fixtures[0].universe, universe)
        XCTAssertEqual(show.fixtures[0].stageX, 0.2)
        XCTAssertEqual(PlotStorage.stored(show).map(\.id), ["w1"])
        XCTAssertFalse(show.fixtures[1].inStorage)

        show = try PlotStorage.drop("w1", x: 1.4, y: -0.2, in: show)
        XCTAssertFalse(show.fixtures[0].inStorage)
        XCTAssertEqual(show.fixtures[0].stageX, 1)
        XCTAssertEqual(show.fixtures[0].stageY, 0)
        XCTAssertEqual(show.fixtures[0].address, address)
        XCTAssertTrue(PlotStorage.stored(show).isEmpty)
        XCTAssertThrowsError(try PlotStorage.drop("zz", x: 0.2, y: 0.2, in: show))
    }

    func testDropClearsALegacyStorageLayerAndWritesMillimetres() throws {
        var show = MCPRig.show()
        show.fixtures[0].layerID = "storage"
        show.fixtures[0].xMM = 100
        show.fixtures[0].yMM = 200
        XCTAssertTrue(PlotStorage.stored(show).map(\.id).contains("w1"))
        show = try PlotStorage.drop("w1", x: 2_500, y: 1_000, in: show)
        XCTAssertFalse(show.fixtures[0].isParked)
        XCTAssertEqual(show.fixtures[0].layerID, "stage")
        XCTAssertEqual(show.fixtures[0].xMM, 2_500)
        XCTAssertEqual(show.fixtures[0].yMM, 1_000)
        let room = PlotMath.room(show)
        XCTAssertEqual(show.fixtures[0].stageX ?? -1, 2_500 / room.widthMM, accuracy: 0.0001)
    }

    func testStripHitTesting() {
        XCTAssertFalse(StorageStrip.inStrip(y: 100, columnHeight: 400, stripHeight: 78))
        XCTAssertTrue(StorageStrip.inStrip(y: 322, columnHeight: 400, stripHeight: 78))
        XCTAssertTrue(StorageStrip.inStrip(y: 480, columnHeight: 400, stripHeight: 78))
        XCTAssertFalse(StorageStrip.inStrip(y: 10, columnHeight: 20, stripHeight: 78))
        let fraction = StorageStrip.plotFraction(x: 28, y: 28, plotWidth: 228, plotHeight: 128)
        XCTAssertEqual(fraction?.x ?? -1, 0, accuracy: 1e-12)
        XCTAssertEqual(fraction?.y ?? -1, 1, accuracy: 1e-12)
        XCTAssertNil(StorageStrip.plotFraction(x: -1, y: 10, plotWidth: 200, plotHeight: 100))
        let data = StorageStrip.dataPoint(fractionX: 0.5, fractionY: 0.25, minX: 10, minY: 20, spanX: 40, spanY: 80)
        XCTAssertEqual(data.x, 30, accuracy: 1e-12)
        XCTAssertEqual(data.y, 40, accuracy: 1e-12)
    }
}
