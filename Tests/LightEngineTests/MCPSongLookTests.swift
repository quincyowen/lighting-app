import XCTest
@testable import LightEngine

final class MCPSongLookTests: XCTestCase {
    func testBuildSongLookRotatesPaletteAndScalesEnergy() throws {
        let e = try MCPRig.engine()
        let cues = e.buildSongLook(song: "Grace", sections: ["Verse", "Chorus", "Verse"], palette: ["#FF0000", "#0000FF"], energies: [0, 1], targets: ["w1", "w2"])
        XCTAssertEqual(cues.map { $0.id }, ["grace-1", "grace-2", "grace-3"])
        XCTAssertEqual(cues.map { $0.name }, ["Grace - Verse 1", "Grace - Chorus", "Grace - Verse 2"])
        XCTAssertEqual(cues[0].fixtureValues["w1"]?["red"]?.value, 1)
        XCTAssertEqual(cues[0].fixtureValues["w1"]?["blue"]?.value, 0)
        XCTAssertEqual(cues[0].fixtureValues["w2"]?["blue"]?.value, 1)
        XCTAssertEqual(cues[1].fixtureValues["w1"]?["blue"]?.value, 1)
        XCTAssertEqual(cues[1].fixtureValues["w2"]?["red"]?.value, 1)
        XCTAssertEqual(cues[0].fixtureValues["w1"]?["white"]?.value, 0)
        XCTAssertEqual(try XCTUnwrap(cues[0].fixtureValues["w1"]?["dimmer"]?.value), 0.35, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(cues[1].fixtureValues["w1"]?["dimmer"]?.value), 1.0, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(cues[2].fixtureValues["w1"]?["dimmer"]?.value), 0.675, accuracy: 0.0001)
        XCTAssertTrue(MCPRig.level(e, "w1", "red") == nil, "the programmer must stay untouched")
    }

    func testMoverGoboSpinAndEmptyCases() throws {
        let e = try MCPRig.engine()
        let cues = e.buildSongLook(song: "Grace", sections: ["Verse", "Chorus"], palette: ["#00FF00"], energies: [0, 1], targets: ["m1"])
        XCTAssertEqual(try XCTUnwrap(cues[0].fixtureValues["m1"]?["gobo_rotation"]?.value), 0.05, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(cues[1].fixtureValues["m1"]?["gobo_rotation"]?.value), 0.30, accuracy: 0.0001)
        XCTAssertEqual(cues[0].fixtureValues["m1"]?["green"]?.value, 1)
        XCTAssertNil(cues[0].fixtureValues["w1"])
        XCTAssertTrue(e.buildSongLook(song: "G", sections: ["A"], palette: ["nope"], energies: [], targets: ["m1"]).isEmpty)
        XCTAssertTrue(e.buildSongLook(song: "G", sections: [], palette: ["#fff"], energies: [], targets: ["m1"]).isEmpty)
        XCTAssertTrue(e.buildSongLook(song: "G", sections: ["A"], palette: ["#fff"], energies: [], targets: ["nobody"]).isEmpty)
    }

    func testTool() throws {
        let e = try MCPRig.engine()
        let r = MCPSongLookTool.call(e, ["song": "Grace", "sections": ["Verse", "Chorus"], "palette": ["#ff8800", "#0088ff"], "targets": ["washes"], "energies": [0.5, 1]])
        XCTAssertFalse(r.isError)
        let decoded = ShowCueImport.decode(r.text)
        XCTAssertEqual(decoded.map { $0.name }, ["Grace - Verse", "Grace - Chorus"])
        let mark = MCPSongLookTool.call(e, ["song": "Grace", "sections": ["Verse", "Chorus"], "palette": ["#ff8800", "#0088ff"], "targets": ["washes"], "energies": [5, 10]])
        XCTAssertEqual(mark.text, r.text)
        XCTAssertEqual(MCPSongLookTool.call(e, ["song": "G", "sections": ["A"], "palette": ["zzz"], "targets": ["washes"]]), .fail("No valid hex colors in palette"))
        XCTAssertEqual(MCPSongLookTool.call(e, ["song": "G", "sections": [String](), "palette": ["#fff"], "targets": ["washes"]]), .fail("No sections"))
        XCTAssertEqual(MCPSongLookTool.call(e, ["song": "G", "sections": ["A"], "palette": ["#fff"], "targets": ["nobody"]]), .fail("No fixtures matched the targets"))
        XCTAssertTrue(MCPSongLookTool.call(e, ["song": "G"]).isError)
    }
}
