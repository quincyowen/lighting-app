import XCTest
@testable import LightEngine

final class LightkeyShowTests: XCTestCase {
    func testPageScopedNoteDoesNotFireOnAnotherPage() throws {
        let show = Show(
            name: "Pages",
            fixtureTypes: [FixtureType(id: "dim", name: "Dim", modes: [FixtureMode(id: "d", name: "D", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)])])],
            fixtures: [Fixture(id: "a", typeID: "dim", modeID: "d", universe: 1, address: 1)],
            cues: [Cue(id: "c1", name: "One"), Cue(id: "c2", name: "Two")],
            playbacks: [
                Playback(id: "p1", name: "One", priority: 1, cueIDs: ["c1"], moveInBlack: false),
                Playback(id: "p2", name: "Two", priority: 1, cueIDs: ["c2"], moveInBlack: false),
            ],
            pages: [Page(id: 0, name: "Main", playbackIDs: ["p1"]), Page(id: 1, name: "Other", playbackIDs: ["p2"])],
            midi: [
                MIDIBinding(channel: 16, note: 2, action: .toggle, playbackID: "p1", livePage: 0),
                MIDIBinding(channel: 16, note: 2, action: .toggle, playbackID: "p2", livePage: 1),
                MIDIBinding(channel: 16, note: 0, action: .page, livePage: 1),
            ]
        )
        let engine = try Engine(show: show)
        _ = try engine.handleMIDI(channel: 16, note: 2, velocity: 127, noteOn: true)
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "p1" }?.active, true)
        XCTAssertNotEqual(engine.stream.latest?.playbacks.first { $0.id == "p2" }?.active, true)
        try engine.handleProgramChange(channel: 16, program: 0)
        XCTAssertEqual(engine.currentPage, 1)
    }

    func testReal2002ProjectImportsTheSundayPage() throws {
        let url = URL(fileURLWithPath: "/Users/judsonbartels/Developer/lighting-app-imports/2002.lightkeyproj")
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        let data = try Data(contentsOf: url)
        let imported = try ShowImport.importData(data, filename: "2002.lightkeyproj", library: [])
        guard case .show(let show, _) = imported else {
            XCTFail("expected a show")
            return
        }
        XCTAssertEqual(show.name, "2002")
        XCTAssertEqual(show.fixtures.count, 59)
        XCTAssertGreaterThan(show.scene?.artwork?.filter { $0.kind == "image" }.count ?? 0, 0)
        let beam = show.fixtureTypes.first { $0.name.contains("230W") }
        let gobos = beam?.wheels.first { $0.name == "Gobo" }?.slots.map(\.name) ?? []
        XCTAssertTrue(gobos.contains { $0.localizedCaseInsensitiveContains("open") })
        XCTAssertTrue(gobos.contains { $0.localizedCaseInsensitiveContains("prong") })
        XCTAssertEqual(show.fixtures.first { $0.name == "C1" }?.address, 1)
        XCTAssertEqual(show.fixtures.first { $0.name == "MH1" }?.address, 312)
        XCTAssertNotNil(show.fixtures.first { $0.name == "MH1" }?.xMM)
        let page = try XCTUnwrap(show.pages.first { $0.name == "Main Service1!" })
        XCTAssertEqual(page.id, 0)
        XCTAssertTrue(page.frames.contains { $0.title == "Preach" })
        XCTAssertTrue(page.frames.contains { $0.kind == "frame" && $0.title == "Worship" })
        XCTAssertTrue(show.midi.contains { $0.channel == 16 && $0.action == .page && $0.note == 0 && $0.livePage == 0 })
        XCTAssertTrue(show.midi.contains { $0.channel == 16 && $0.controller == 1 && $0.controllerValue == 3 && $0.action == .go })
        XCTAssertGreaterThan(show.presets.filter { $0.folder?.contains("Song") == true }.count, 10)
        let engine = try Engine(show: show)
        XCTAssertEqual(engine.currentPage, 0)
    }
}
