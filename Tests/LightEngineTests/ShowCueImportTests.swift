import XCTest
@testable import LightEngine

final class ShowCueImportTests: XCTestCase {
    private func cues() -> [Cue] {
        [
            Cue(id: "way-maker-1", name: "Way Maker - Verse", fadeIn: 2, fadeOut: 2, fixtureValues: ["w1": ["dimmer": CueCell(value: 0.5)]]),
            Cue(id: "way-maker-2", name: "Way Maker - Chorus", fadeIn: 2, fadeOut: 2, fixtureValues: ["w1": ["dimmer": CueCell(value: 1)], "ghost": ["dimmer": CueCell(value: 1)]]),
        ]
    }

    func testDecodeAndHelpers() throws {
        let list = cues()
        let arrayText = String(data: try JSONEncoder().encode(list), encoding: .utf8)!
        let oneText = String(data: try JSONEncoder().encode(list[0]), encoding: .utf8)!
        XCTAssertEqual(ShowCueImport.decode("  " + arrayText + "\n").map { $0.id }, ["way-maker-1", "way-maker-2"])
        XCTAssertEqual(ShowCueImport.decode(oneText).map { $0.name }, ["Way Maker - Verse"])
        XCTAssertEqual(ShowCueImport.decode("not json"), [])
        XCTAssertEqual(ShowCueImport.unknownFixtures(list, in: MCPRig.show()), ["ghost"])
        XCTAssertEqual(ShowCueImport.songName(list), "Way Maker")
        XCTAssertNil(ShowCueImport.songName([list[0], Cue(id: "x", name: "Other - Verse", fadeIn: 0, fadeOut: 0, fixtureValues: [:])]))
        XCTAssertNil(ShowCueImport.songName([Cue(id: "x", name: "Plain", fadeIn: 0, fadeOut: 0, fixtureValues: [:])]))
        XCTAssertNil(ShowCueImport.songName([]))
    }

    func testMergeAddsReplacesAndMakesPlayback() {
        let show = MCPRig.show()
        let first = ShowCueImport.merged(show, cues: cues(), playbackName: "Way Maker!")
        XCTAssertEqual(first.cues.map { $0.id }, ["c1", "c2", "way-maker-1", "way-maker-2"])
        XCTAssertEqual(first.playbacks.map { $0.id }, ["p1", "p2", "way-maker"])
        XCTAssertEqual(first.playbacks[2].cueIDs, ["way-maker-1", "way-maker-2"])
        XCTAssertEqual(first.playbacks[2].name, "Way Maker!")
        var revised = cues()
        revised[0].name = "Way Maker - Verse 1"
        let second = ShowCueImport.merged(first, cues: [revised[0]], playbackName: "way maker")
        XCTAssertEqual(second.cues.count, 4)
        XCTAssertEqual(second.cues[2].name, "Way Maker - Verse 1")
        XCTAssertEqual(second.playbacks.count, 3)
        XCTAssertEqual(second.playbacks[2].cueIDs, ["way-maker-1"])
        let bare = ShowCueImport.merged(show, cues: cues(), playbackName: nil)
        XCTAssertEqual(bare.cues.count, 4)
        XCTAssertEqual(bare.playbacks.count, 2)
        XCTAssertEqual(ShowCueImport.merged(show, cues: cues(), playbackName: "???").playbacks.last?.id, "imported")
    }
}
