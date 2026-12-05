import XCTest
@testable import LightEngine

final class MCPImportCuesTests: XCTestCase {
    private func tempShow() throws -> String {
        let dir = NSTemporaryDirectory() + "mcp-import-" + UUID().uuidString
        try FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        let path = dir + "/show.json"
        try JSONEncoder().encode(MCPRig.show()).write(to: URL(fileURLWithPath: path))
        return path
    }

    private func cuesJSON() throws -> String {
        let cues = [
            Cue(id: "gratitude-1", name: "Gratitude - Verse", fadeIn: 2, fadeOut: 2, fixtureValues: ["w1": ["dimmer": CueCell(value: 0.5)]]),
            Cue(id: "gratitude-2", name: "Gratitude - Chorus", fadeIn: 2, fadeOut: 2, fixtureValues: ["w1": ["dimmer": CueCell(value: 1)]]),
        ]
        return String(data: try JSONEncoder().encode(cues), encoding: .utf8)!
    }

    func testImportWritesShowAndBackup() throws {
        let path = try tempShow()
        let original = try Data(contentsOf: URL(fileURLWithPath: path))
        let r = try ShowCueFile.importCues(showPath: path, cuesJSON: try cuesJSON(), now: Date(timeIntervalSince1970: 1000))
        XCTAssertEqual(r.cueCount, 2)
        XCTAssertEqual(r.playbackID, "gratitude")
        XCTAssertEqual(r.backupPath, path + ".bak-1000")
        XCTAssertEqual(try Data(contentsOf: URL(fileURLWithPath: r.backupPath)), original)
        let show = try Show.load(from: URL(fileURLWithPath: path))
        XCTAssertEqual(show.cues.map { $0.id }, ["c1", "c2", "gratitude-1", "gratitude-2"])
        XCTAssertEqual(show.playbacks.last?.cueIDs, ["gratitude-1", "gratitude-2"])
        let again = try ShowCueFile.importCues(showPath: path, cuesJSON: try cuesJSON(), now: Date(timeIntervalSince1970: 1000))
        XCTAssertEqual(again.backupPath, path + ".bak-1000-2")
        XCTAssertEqual(try Show.load(from: URL(fileURLWithPath: path)).cues.count, 4)
    }

    func testUnknownFixtureWritesNothing() throws {
        let path = try tempShow()
        let original = try Data(contentsOf: URL(fileURLWithPath: path))
        let ghost = String(data: try JSONEncoder().encode([Cue(id: "g-1", name: "G - Verse", fadeIn: 1, fadeOut: 1, fixtureValues: ["ghost": ["dimmer": CueCell(value: 1)]])]), encoding: .utf8)!
        XCTAssertEqual(MCPImportCuesTool.call(showPath: path, ["cues": ghost]), .fail("Cues use fixtures that are not in the show: ghost"))
        XCTAssertEqual(try Data(contentsOf: URL(fileURLWithPath: path)), original)
        let siblings = try FileManager.default.contentsOfDirectory(atPath: (path as NSString).deletingLastPathComponent)
        XCTAssertEqual(siblings, ["show.json"])
    }

    func testToolAndErrors() throws {
        let path = try tempShow()
        let ok = MCPImportCuesTool.call(showPath: path, ["cues": try cuesJSON()])
        XCTAssertFalse(ok.isError)
        XCTAssertTrue(ok.text.hasPrefix("Imported 2 cue(s) into playback gratitude. Backup: "))
        XCTAssertEqual(MCPImportCuesTool.call(showPath: path, ["cues": "nope"]), .fail("No cues found in that JSON"))
        XCTAssertEqual(MCPImportCuesTool.call(showPath: path, [:]), .fail("missing cues"))
        XCTAssertEqual(MCPImportCuesTool.call(showPath: path + ".missing", ["cues": try cuesJSON()]), .fail("Cannot read show file: " + path + ".missing"))
    }
}
