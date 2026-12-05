import XCTest
@testable import LightEngine

final class MCPCueFromSlideTests: XCTestCase {
    private func cue(_ r: MCPToolResult, file: StaticString = #filePath, line: UInt = #line) throws -> Cue {
        XCTAssertFalse(r.isError, r.text, file: file, line: line)
        let cues = try JSONDecoder().decode([Cue].self, from: Data(r.text.utf8))
        XCTAssertEqual(cues.count, 1, file: file, line: line)
        return try XCTUnwrap(cues.first)
    }

    func testMatchesBuildSongLookForOneSection() throws {
        let e = try MCPRig.engine()
        let c = try cue(MCPCueFromSlideTool.call(e, ["label": " Chorus 2 ", "targets": ["washes"], "palette": ["#ff0000"], "song": "Grace", "fade": 3]))
        let expected = try XCTUnwrap(e.buildSongLook(song: "Grace", sections: ["Chorus 2"], palette: ["#ff0000"],
                                                     energies: [SectionEnergy.guess("Chorus 2")], targets: ["washes"], fade: 3).first)
        XCTAssertEqual(c, expected)
        XCTAssertEqual(c.fadeIn, 3, accuracy: 1e-9)
    }

    func testEnergyFollowsTheLabelUnlessGiven() throws {
        let e = try MCPRig.engine()
        let chorus = try cue(MCPCueFromSlideTool.call(e, ["label": "Chorus", "targets": ["w1"]]))
        let verse = try cue(MCPCueFromSlideTool.call(e, ["label": "Verse 1", "targets": ["w1"]]))
        let quiet = try cue(MCPCueFromSlideTool.call(e, ["label": "Chorus", "targets": ["w1"], "energy": 0.1]))
        let c = try XCTUnwrap(chorus.fixtureValues["w1"]?["dimmer"]?.value)
        let v = try XCTUnwrap(verse.fixtureValues["w1"]?["dimmer"]?.value)
        let q = try XCTUnwrap(quiet.fixtureValues["w1"]?["dimmer"]?.value)
        XCTAssertGreaterThan(c, v)
        XCTAssertLessThan(q, c)
        let mark = try cue(MCPCueFromSlideTool.call(e, ["label": "Chorus", "targets": ["w1"], "energy": 8]))
        let fraction = try cue(MCPCueFromSlideTool.call(e, ["label": "Chorus", "targets": ["w1"], "energy": 0.8]))
        XCTAssertEqual(mark.fixtureValues["w1"]?["dimmer"]?.value, fraction.fixtureValues["w1"]?["dimmer"]?.value)
    }

    func testDefaultPaletteIsWarmWhite() throws {
        let e = try MCPRig.engine()
        let plain = try cue(MCPCueFromSlideTool.call(e, ["label": "Bridge", "targets": ["w1"]]))
        let warm = try cue(MCPCueFromSlideTool.call(e, ["label": "Bridge", "targets": ["w1"], "palette": MCPCueFromSlideTool.defaultPalette]))
        XCTAssertEqual(plain, warm)
        XCTAssertEqual(MCPCueFromSlideTool.defaultPalette, ["#FFD8A8"])
    }

    func testFailures() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPCueFromSlideTool.call(e, ["label": "   ", "targets": ["w1"]]), .fail("No slide label"))
        XCTAssertEqual(MCPCueFromSlideTool.call(e, ["label": "Verse", "targets": ["w1"], "palette": ["blue-ish"]]), .fail("No valid hex colors in palette"))
        XCTAssertEqual(MCPCueFromSlideTool.call(e, ["label": "Verse", "targets": ["nobody"]]), .fail("No fixtures matched the targets"))
        XCTAssertTrue(MCPCueFromSlideTool.call(e, ["targets": ["w1"]]).isError)
        XCTAssertTrue(MCPCueFromSlideTool.call(e, ["label": "Verse", "targets": ["w1"], "energy": 11]).isError)
    }
}
