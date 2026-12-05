import LightEngine
import XCTest
@testable import Lighting

/// The prototype path with no rig: New Show, patch from the built-in library, set a color, record a cue,
/// play it, and read the result from the stage frame and the DMX monitor data.
@MainActor
final class PrototypeFlowTests: XCTestCase {
    private func emptySession() -> ShowSession {
        let show = Show(name: "Flow", fixtureTypes: [], fixtures: [], cues: [], playbacks: [], pages: [Page(id: 1, name: "Main", playbackIDs: [])])
        return ShowSession(show: show, services: false, persist: false, locked: false, fileURL: nil, prime: false, exportDirectory: nil, startLive: false)
    }

    func testNewShowPatchRecordPlayAndMonitor() throws {
        let session = emptySession()
        session.newShow()
        let stock = Set(session.show.fixtureTypes.map(\.id))
        XCTAssertTrue(Set(["dimmer", "par-rgb", "par-rgbw", "mh-wash"]).isSubset(of: stock))

        let type = try XCTUnwrap(session.show.fixtureTypes.first { $0.id == "par-rgbw" })
        let mode = try XCTUnwrap(type.modes.first).id
        session.addFixtures(typeID: "par-rgbw", modeID: mode, name: "Front", count: 2, universe: 1, address: 1)
        XCTAssertEqual(session.show.fixtures.count, 2)
        let ids = session.show.fixtures.map(\.id)

        session.selectedFixtureIDs = Set(ids)
        session.setLevel(attribute: "dimmer", value: 1)
        session.setLevel(attribute: "red", value: 1)
        session.setLevel(attribute: "green", value: 0)
        session.setLevel(attribute: "blue", value: 0)
        XCTAssertTrue(session.programmerOn)

        session.recordProgrammer(named: "Warm Wash", fade: 1)
        XCTAssertEqual(session.show.cues.map(\.name), ["Warm Wash"])
        XCTAssertEqual(session.show.playbacks.count, 1)
        XCTAssertFalse(session.programmerOn, "Record clears the programmer so Go can play the cue")

        session.go()
        session.advance(3)
        for id in ids {
            XCTAssertEqual(session.level(fixture: id, attribute: "dimmer") ?? 0, 1, accuracy: 0.02)
            XCTAssertEqual(session.level(fixture: id, attribute: "red") ?? 0, 1, accuracy: 0.02)
            XCTAssertEqual(session.level(fixture: id, attribute: "blue") ?? 1, 0, accuracy: 0.02)
        }
        let universe = try XCTUnwrap(session.outputUniverses()[1])
        XCTAssertGreaterThan(universe.prefix(16).filter { $0 > 0 }.count, 0, "the DMX monitor has live values")
        let live = try XCTUnwrap(session.rendered.fixtures.first { $0.id == ids[0] })
        XCTAssertEqual(live.dimmer, 1, accuracy: 0.02)
        XCTAssertEqual(live.red, 1, accuracy: 0.02)
    }

    func testStageDragAndSimulatedOutput() throws {
        let session = emptySession()
        session.newShow()
        let type = try XCTUnwrap(session.show.fixtureTypes.first { $0.id == "par-rgb" })
        session.addFixtures(typeID: "par-rgb", modeID: try XCTUnwrap(type.modes.first).id, name: "Par", count: 1, universe: 1, address: 1)
        let id = try XCTUnwrap(session.show.fixtures.first).id

        session.dragFixtureOnStage(id, x: 0.25, y: 0.75)
        let fixture = try XCTUnwrap(session.show.fixtures.first)
        let spot = StagePlacement.point(of: fixture, index: 0, count: 1, room: PlotMath.room(session.show))
        XCTAssertEqual(spot.x, 0.25, accuracy: 0.03)
        XCTAssertEqual(spot.y, 0.75, accuracy: 0.03)

        session.edit { $0.settings.simulateOutput = true }
        XCTAssertFalse(DeskOutput.plan(session.show.settings).transmits)
        session.selectedFixtureIDs = [id]
        session.setLevel(attribute: "dimmer", value: 1)
        session.advance(1)
        XCTAssertNotNil(session.outputUniverses()[1], "simulated output still feeds the monitor")
    }
}
