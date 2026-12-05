import LightEngine
import XCTest
@testable import Lighting

@MainActor
final class StageDragSnapTests: XCTestCase {
    private func session() throws -> (ShowSession, String) {
        let show = Show(name: "Snap", fixtureTypes: [], fixtures: [], cues: [], playbacks: [], pages: [Page(id: 1, name: "Main", playbackIDs: [])])
        let s = ShowSession(show: show, services: false, persist: false, locked: false, fileURL: nil, prime: false, exportDirectory: nil, startLive: false)
        s.newShow()
        let type = try XCTUnwrap(s.show.fixtureTypes.first { $0.id == "par-rgb" })
        s.addFixtures(typeID: "par-rgb", modeID: try XCTUnwrap(type.modes.first).id, name: "Par", count: 1, universe: 1, address: 1)
        return (s, try XCTUnwrap(s.show.fixtures.first).id)
    }

    private func spot(_ s: ShowSession) throws -> (x: Double, y: Double) {
        let fixture = try XCTUnwrap(s.show.fixtures.first)
        return StagePlacement.point(of: fixture, index: 0, count: s.show.fixtures.count, room: PlotMath.room(s.show))
    }

    func testDragSnapsToTheGrid() throws {
        let (s, id) = try session()
        s.dragFixtureOnStage(id, x: 0.262, y: 0.738, snap: 40)
        let p = try spot(s)
        XCTAssertEqual(p.x, 0.25, accuracy: 0.004)
        XCTAssertEqual(p.y, 0.75, accuracy: 0.004)
        s.dragFixtureOnStage(id, x: 1.3, y: -0.2, snap: 40)
        let q = try spot(s)
        XCTAssertEqual(q.x, 1, accuracy: 0.004)
        XCTAssertEqual(q.y, 0, accuracy: 0.004)
    }

    func testNoSnapKeepsTheExactSpot() throws {
        let (s, id) = try session()
        s.dragFixtureOnStage(id, x: 0.262, y: 0.738)
        let p = try spot(s)
        XCTAssertEqual(p.x, 0.262, accuracy: 0.004)
        XCTAssertEqual(p.y, 0.738, accuracy: 0.004)
        s.dragFixtureOnStage(id, x: 0.262, y: 0.738, snap: 0)
        XCTAssertEqual(try spot(s).x, 0.262, accuracy: 0.004)
    }
}
