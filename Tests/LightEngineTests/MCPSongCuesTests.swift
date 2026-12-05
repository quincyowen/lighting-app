import XCTest
@testable import LightEngine

final class MCPSongCuesTests: XCTestCase {
    func testLabelsSlugAndBuild() {
        XCTAssertEqual(SongCues.labels(["Verse", " Chorus", "Verse", "Chorus ", "Bridge", "Chorus 3"]), ["Verse 1", "Chorus 1", "Verse 2", "Chorus 2", "Bridge", "Chorus 3"])
        XCTAssertEqual(SongCues.slug("10,000 Reasons!"), "10-000-reasons")
        XCTAssertEqual(SongCues.slug("  Way Maker "), "way-maker")
        let cues = SongCues.build(song: "Way Maker", sections: ["Verse", "Chorus", "Verse"], look: ["w1": ["dimmer": 1, "red": 0.5]], energies: [0, 1], fade: 3)
        XCTAssertEqual(cues.map { $0.id }, ["way-maker-1", "way-maker-2", "way-maker-3"])
        XCTAssertEqual(cues.map { $0.name }, ["Way Maker - Verse 1", "Way Maker - Chorus", "Way Maker - Verse 2"])
        XCTAssertEqual(cues[0].fixtureValues["w1"]?["dimmer"]?.value ?? -1, 0.35, accuracy: 1e-9)
        XCTAssertEqual(cues[1].fixtureValues["w1"]?["dimmer"]?.value ?? -1, 1, accuracy: 1e-9)
        XCTAssertEqual(cues[2].fixtureValues["w1"]?["dimmer"]?.value ?? -1, 0.675, accuracy: 1e-9)
        XCTAssertEqual(cues[2].fixtureValues["w1"]?["red"]?.value, 0.5)
        XCTAssertEqual(cues[0].fadeIn, 3)
    }

    func testToolCall() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPSongCuesTool.call(e, ["song": "Gratitude", "sections": ["Verse"]]), .fail("Set a look first (the programmer is empty)"))
        try e.setProgrammer(fixture: "m1", attribute: "dimmer", value: 0.8)
        XCTAssertEqual(MCPSongCuesTool.call(e, ["song": "Gratitude", "sections": []]), .fail("No sections"))
        let result = MCPSongCuesTool.call(e, ["song": "Gratitude", "sections": ["Verse", "Bridge"], "energies": [0.2, 1], "fade": 4])
        XCTAssertFalse(result.isError)
        let cues = try JSONDecoder().decode([Cue].self, from: Data(result.text.utf8))
        XCTAssertEqual(cues.map { $0.name }, ["Gratitude - Verse", "Gratitude - Bridge"])
        XCTAssertEqual(cues[1].fixtureValues["m1"]?["dimmer"]?.value ?? -1, 0.8, accuracy: 1e-9)
        XCTAssertEqual(cues[0].fadeOut, 4)
        XCTAssertEqual(MCPSongCuesTool.call(e, ["sections": ["Verse"]]), .fail("missing song"))
        let eight = MCPSongCuesTool.call(e, ["song": "Gratitude", "sections": ["Chorus"], "energies": [8]])
        let fraction = MCPSongCuesTool.call(e, ["song": "Gratitude", "sections": ["Chorus"], "energies": [0.8]])
        XCTAssertEqual(eight.text, fraction.text)
    }
}
