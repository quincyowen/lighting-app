import AppKit
import SwiftUI
import LightEngine

enum AX {
    static let design = "design-tab"
    static let live = "live-tab"
    static let go = "go-button"
    static let back = "back-button"
    static let blackout = "blackout-button"
    static let lock = "lock-button"
    static let unlock = "unlock-button"
    static let cueName = "cue-name-field"
    static let cueGo = "cue-go-button"
    static let addFixture = "add-fixture"
    static let stage = "stage-view"
    static let stageVisualizer = "stage-visualizer"
    static let stageDimension = "stage-dimension"
    static let stage3D = "stage-3d"
    static let stageHaze = "stage-haze"
    static let stageHang = "stage-hang"
    static let stageMount = "stage-mount"
    static let stageCameraFront = "stage-camera-front"
    static let stageCameraTop = "stage-camera-top"
    static let stageCameraFOH = "stage-camera-foh"
    static let effectPad = "effect-pad"
    static let dmxMonitor = "dmx-monitor"
    static let stack = "playback-stack"
}

enum ConsoleTheme {
    static let background = Color(red: 0.09, green: 0.10, blue: 0.12)
    static let panel = Color(red: 0.14, green: 0.15, blue: 0.18)
    static let raised = Color(red: 0.18, green: 0.20, blue: 0.24)
    static let line = Color.white.opacity(0.08)
    static let text = Color.white.opacity(0.94)
    static let secondary = Color.white.opacity(0.58)
    static let go = Color(red: 0.96, green: 0.62, blue: 0.16)
    static let back = Color(red: 0.36, green: 0.58, blue: 0.96)
    static let blackout = Color(red: 0.86, green: 0.22, blue: 0.24)
    static let active = Color(red: 0.28, green: 0.78, blue: 0.46)

    static func playback(_ id: String, order: [String]) -> Color {
        if id == Engine.programmerOwnerID { return Color(red: 0.35, green: 0.9, blue: 0.95) }
        if id == Engine.parkOwnerID { return Color(red: 0.95, green: 0.55, blue: 0.2) }
        let palette: [Color] = [
            Color(red: 0.95, green: 0.55, blue: 0.18),
            Color(red: 0.32, green: 0.72, blue: 0.98),
            Color(red: 0.45, green: 0.82, blue: 0.38),
            Color(red: 0.78, green: 0.42, blue: 0.86),
            Color(red: 0.95, green: 0.82, blue: 0.28),
            Color(red: 0.92, green: 0.38, blue: 0.42),
            Color(red: 0.40, green: 0.88, blue: 0.78),
        ]
        let index = order.firstIndex(of: id) ?? 0
        return palette[index % palette.count]
    }
}

struct FixtureLook: Equatable {
    var red: Double
    var green: Double
    var blue: Double
    var dimmer: Double
    var pan: Double
    var tilt: Double
    var outline: String?

    var display: Color {
        Color(red: red * dimmer, green: green * dimmer, blue: blue * dimmer)
    }
}

struct StackRow: Identifiable, Equatable {
    var id: String
    var name: String
    var priority: Int
    var priorityLabel: String
    var state: String
    var detail: String
    var ownerKey: String
}

enum FixtureMath {
    static func mode(of fixture: Fixture, in show: Show) -> FixtureMode? {
        guard let type = show.fixtureTypes.first(where: { $0.id == fixture.typeID }) else { return nil }
        return type.modes.first(where: { $0.id == fixture.modeID })
    }

    static func channels(of fixture: Fixture, in show: Show) -> [ChannelDef] {
        mode(of: fixture, in: show)?.channels ?? []
    }

    static func slotWidth(_ resolution: Resolution) -> Int {
        resolution == .bit16 ? 2 : 1
    }

    static func footprint(_ mode: FixtureMode) -> Int {
        mode.channels.reduce(0) { $0 + slotWidth($1.resolution) }
    }

    static func slug(_ text: String) -> String {
        let pieces = text.lowercased().split { !$0.isLetter && !$0.isNumber }
        let joined = pieces.joined(separator: "-")
        return joined.isEmpty ? "item" : joined
    }

    static func uniqueID(_ base: String, taken: Set<String>) -> String {
        let root = slug(base)
        if !taken.contains(root) { return root }
        var number = 2
        while taken.contains("\(root)-\(number)") { number += 1 }
        return "\(root)-\(number)"
    }

    static func occupied(_ show: Show) -> [Int: Set<Int>] {
        var map: [Int: Set<Int>] = [:]
        for fixture in show.fixtures {
            guard let mode = mode(of: fixture, in: show) else { continue }
            var address = fixture.address
            for channel in mode.channels {
                let width = slotWidth(channel.resolution)
                for slot in address..<(address + width) {
                    map[fixture.universe, default: []].insert(slot)
                }
                address += width
            }
        }
        return map
    }

    /// Next free start addresses, skipping slots that are already patched.
    static func place(count: Int, footprint: Int, universe: Int, address: Int, show: Show) -> [(universe: Int, address: Int)] {
        var used = occupied(show)
        var universe = max(1, universe)
        var address = max(1, address)
        let width = max(1, footprint)
        var placed: [(universe: Int, address: Int)] = []
        var guardrail = 0
        while placed.count < count && guardrail < 100_000 {
            guardrail += 1
            if address + width - 1 > 512 {
                universe += 1
                address = 1
                continue
            }
            let range = address..<(address + width)
            let clash = range.contains { used[universe, default: []].contains($0) }
            if clash {
                address += 1
                continue
            }
            placed.append((universe, address))
            for slot in range { used[universe, default: []].insert(slot) }
            address += width
        }
        return placed
    }

    static func position(of fixture: Fixture, index: Int) -> CGPoint {
        if let x = fixture.stageX, let y = fixture.stageY {
            return CGPoint(x: min(1, max(0, x)), y: min(1, max(0, y)))
        }
        let column = index % 6
        let row = index / 6
        return CGPoint(x: 0.12 + Double(column) * 0.15, y: 0.18 + Double(row) * 0.22)
    }

    static func channel(_ fixture: Fixture, show: Show, kind: AttributeKind, names: [String], fallback: Bool = true) -> ChannelDef? {
        let list = channels(of: fixture, in: show).filter { $0.kind == kind && !$0.gap }
        for name in names {
            if let found = list.first(where: { $0.attribute.compare(name, options: .caseInsensitive) == .orderedSame }) {
                return found
            }
        }
        for name in names {
            if let found = list.first(where: { $0.attribute.lowercased().contains(name.lowercased()) }) {
                return found
            }
        }
        return fallback ? list.first : nil
    }
}

enum ShowFile {
    static func encode(_ show: Show) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(show)
    }

    static func write(_ show: Show, to url: URL) throws {
        try encode(show).write(to: url, options: .atomic)
    }

    static func supportDirectory() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let directory = base.appendingPathComponent("Lighting", isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    static var autosaveURL: URL {
        supportDirectory().appendingPathComponent("Autosave.json")
    }

    static func sampleURL() -> URL? {
        if let bundled = Bundle.main.url(forResource: "sample-show", withExtension: "json") {
            return bundled
        }
        let source = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Samples/sample-show.json")
        if FileManager.default.fileExists(atPath: source.path) { return source }
        return nil
    }

    static func loadSample() -> Show {
        if let url = sampleURL(), let show = try? Show.load(from: url) { return show }
        return Show(
            name: "Untitled Show",
            fixtureTypes: [],
            fixtures: [],
            cues: [],
            playbacks: [],
            pages: [Page(id: 1, name: "Main", playbackIDs: [])]
        )
    }
}

enum IPv4 {
    static func isValid(_ host: String) -> Bool {
        var address = in_addr()
        return host.withCString { inet_pton(AF_INET, $0, &address) } == 1
    }
}

extension LightError: LocalizedError {
    public var errorDescription: String? { message }
}

extension ButtonMode: CaseIterable {
    public static var allCases: [ButtonMode] { [.go, .toggle, .flash, .temp] }
}

extension FaderMode: CaseIterable {
    public static var allCases: [FaderMode] { [.master, .manual] }
}

extension MIDIAction: CaseIterable {
    public static var allCases: [MIDIAction] { [.go, .back, .release, .toggle, .flash, .temp, .blackout, .cue, .page] }
}
