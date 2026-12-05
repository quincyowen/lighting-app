import XCTest
@testable import LightEngine

final class MCPSuggestEnergiesTests: XCTestCase {
    func testSuggestsEnergiesInOrder() throws {
        let e = try MCPRig.engine()
        let r = MCPSuggestEnergiesTool.call(e, ["sections": ["Intro", "Verse", "Pre-Chorus", "Chorus", "Bridge", "Chorus"]])
        XCTAssertFalse(r.isError)
        let obj = MCPRig.object(r.text)
        XCTAssertEqual(obj["sections"] as? [String], ["Intro", "Verse", "Pre-Chorus", "Chorus", "Bridge", "Chorus"])
        let energies = try XCTUnwrap(obj["energies"] as? [Double])
        XCTAssertEqual(energies.count, 6)
        XCTAssertEqual(energies[0], 0.3, accuracy: 0.0001)
        XCTAssertEqual(energies[2], 0.65, accuracy: 0.0001)
        XCTAssertEqual(energies[3], 0.9, accuracy: 0.0001)
        XCTAssertEqual(energies[4], 0.75, accuracy: 0.0001)
    }

    func testFeedsBuildSongLook() throws {
        let e = try MCPRig.engine()
        let r = MCPSuggestEnergiesTool.call(e, ["sections": ["Verse", "Chorus"]])
        let energies = try XCTUnwrap(MCPRig.object(r.text)["energies"] as? [Double])
        let cues = e.buildSongLook(song: "Grace", sections: ["Verse", "Chorus"], palette: ["#ff0000"], energies: energies, targets: ["w1"])
        XCTAssertEqual(try XCTUnwrap(cues[0].fixtureValues["w1"]?["dimmer"]?.value), 0.35 + 0.65 * 0.45, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(cues[1].fixtureValues["w1"]?["dimmer"]?.value), 0.35 + 0.65 * 0.9, accuracy: 0.0001)
    }

    func testErrors() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPSuggestEnergiesTool.call(e, ["sections": [String]()]), .fail("No sections"))
        XCTAssertTrue(MCPSuggestEnergiesTool.call(e, [:]).isError)
        XCTAssertEqual(MCPSuggestEnergiesTool.spec.name, "suggest_energies")
    }
}
