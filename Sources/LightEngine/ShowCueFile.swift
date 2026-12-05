import Foundation

/// Adds cues to a show file on disk, keeping a backup of the old file.
public enum ShowCueFile {
    public struct Result: Equatable {
        public var cueCount: Int
        public var playbackID: String?
        public var backupPath: String
    }

    public static func importCues(showPath: String, cuesJSON: String, now: Date = Date()) throws -> Result {
        let url = URL(fileURLWithPath: showPath)
        guard let data = try? Data(contentsOf: url) else { throw LightError("Cannot read show file: \(showPath)") }
        let show = try Show.load(from: data)
        let cues = ShowCueImport.decode(cuesJSON)
        if cues.isEmpty { throw LightError("No cues found in that JSON") }
        let unknown = ShowCueImport.unknownFixtures(cues, in: show)
        if !unknown.isEmpty { throw LightError("Cues use fixtures that are not in the show: " + unknown.joined(separator: ", ")) }
        let name = ShowCueImport.songName(cues)
        let merged = ShowCueImport.merged(show, cues: cues, playbackName: name)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let encoded = try encoder.encode(merged)
        _ = try Show.load(from: encoded)
        var backup = showPath + ".bak-" + String(Int(now.timeIntervalSince1970))
        var n = 2
        while FileManager.default.fileExists(atPath: backup) {
            backup = showPath + ".bak-" + String(Int(now.timeIntervalSince1970)) + "-\(n)"
            n += 1
        }
        try data.write(to: URL(fileURLWithPath: backup), options: .atomic)
        try encoded.write(to: url, options: .atomic)
        let ids = cues.map { $0.id }
        let playbackID = name == nil ? nil : merged.playbacks.first(where: { $0.cueIDs == ids })?.id
        return Result(cueCount: cues.count, playbackID: playbackID, backupPath: backup)
    }
}
