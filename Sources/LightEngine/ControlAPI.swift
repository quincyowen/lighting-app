import Foundation

/// One HTTP call on the local control API. Header names are lowercase.
public struct ControlRequest: Equatable {
    public var method: String
    public var path: String
    public var query: [String: String]
    public var headers: [String: String]
    public var body: Data

    public init(
        method: String,
        path: String,
        query: [String: String] = [:],
        headers: [String: String] = [:],
        body: Data = Data()
    ) {
        self.method = method
        self.path = path
        self.query = query
        self.headers = headers
        self.body = body
    }
}

public struct ControlResponse: Equatable {
    public var status: Int
    public var body: Data

    public init(status: Int, body: Data) {
        self.status = status
        self.body = body
    }
}

public struct ControlCue: Codable, Equatable {
    public var id: String
    public var name: String
    public var number: Int?
    public var playbackId: String?
    public var active: Bool
}

public struct ControlPlayback: Codable, Equatable {
    public var id: String
    public var name: String
    public var active: Bool
    public var releasing: Bool
    public var fader: Double
    public var cueId: String?
    public var cueName: String?
    public var button: String
}

public struct ControlButton: Codable, Equatable {
    public var id: String
    public var title: String
    public var playbackId: String
    public var page: Int
    public var kind: String
    public var mode: String
    public var active: Bool
    public var level: Double
}

public struct ControlGroup: Codable, Equatable {
    public var id: String
    public var name: String
    public var master: Double
}

/// Console picture pushed to Companion, Stream Deck, and GET /api/v1/state.
public struct ControlState: Codable, Equatable {
    public var blackout: Bool
    public var grandMaster: Double
    public var page: Int?
    public var cues: [ControlCue]
    public var playbacks: [ControlPlayback]
    public var buttons: [ControlButton]
    public var groups: [ControlGroup]
}

/// Routes and JSON for the local control API. The socket server is separate so tests can call this directly.
public enum ControlRouter {
    public static let eventsPath = "/api/v1/events"

    public static let endpoints = [
        "GET /api/v1",
        "GET /api/v1/state",
        "GET /api/v1/cues",
        "GET /api/v1/playbacks",
        "GET /api/v1/buttons",
        "GET /api/v1/groups",
        "GET /api/v1/events",
        "POST /api/v1/cues/fire",
        "POST /api/v1/cues/release",
        "POST /api/v1/cues/:id/fire",
        "POST /api/v1/cues/:id/release",
        "POST /api/v1/playbacks/fire",
        "POST /api/v1/playbacks/release",
        "POST /api/v1/playbacks/fader",
        "POST /api/v1/playbacks/:id/fire",
        "POST /api/v1/playbacks/:id/release",
        "POST /api/v1/playbacks/:id/fader",
        "POST /api/v1/buttons/fire",
        "POST /api/v1/buttons/release",
        "POST /api/v1/buttons/:id/fire",
        "POST /api/v1/buttons/:id/release",
        "POST /api/v1/groups/master",
        "POST /api/v1/groups/:id/master",
        "POST /api/v1/blackout",
        "GET /api/v1/triggers",
        "POST /api/v1/tempo",
    ]

    public static func handle(_ request: ControlRequest, engine: Engine, token: String = "") -> ControlResponse {
        if !token.isEmpty && !RemoteAuth.authorized(header: request.headers["authorization"], token: token) {
            return fail(401, "Unauthorized")
        }
        let method = request.method.uppercased()
        let split = splitQuery(request.path)
        let path = stripSlash(split.path)
        var query = request.query
        for (key, value) in split.query where query[key] == nil {
            query[key] = value
        }
        let payload = Payload(request.body)
        do {
            switch (method, path) {
            case ("GET", "/api/v1"), ("GET", "/"):
                return ok(indexDocument())
            case ("GET", "/api/v1/state"):
                return ok(state(engine))
            case ("GET", "/api/v1/cues"):
                return ok(state(engine).cues)
            case ("GET", "/api/v1/playbacks"):
                return ok(state(engine).playbacks)
            case ("GET", "/api/v1/buttons"):
                return ok(state(engine).buttons)
            case ("GET", "/api/v1/groups"):
                return ok(state(engine).groups)
            case ("GET", "/api/v1/triggers"):
                return ok(triggers(engine))
            case ("GET", eventsPath):
                return ok(IndexBits(websocket: eventsPath, hint: "Upgrade this request to a WebSocket for state pushes."))
            default:
                break
            }
            if method == "POST", let response = try post(path, payload: payload, query: query, engine: engine) {
                return response
            }
            return fail(404, "Unknown route \(method) \(path)")
        } catch let error as LightError {
            let missing = error.message.hasPrefix("Unknown") || error.message.hasPrefix("No cue")
            return fail(missing ? 404 : 400, error.message)
        } catch {
            return fail(500, String(describing: error))
        }
    }

    /// WebSocket text: either `{"method","path","body"}` or a short `{"op":"fire","target":"cue","id":"..."}`.
    public static func request(fromSocketText text: String) -> Result<ControlRequest, LightError> {
        guard let data = text.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return .failure(LightError("WebSocket message is not a JSON object"))
        }
        if let method = object["method"] as? String, let path = object["path"] as? String {
            let body = jsonData(object["body"]) ?? Data()
            return .success(ControlRequest(method: method, path: path, body: body))
        }
        guard let op = (object["op"] as? String)?.lowercased() else {
            return .failure(LightError("WebSocket message needs op or method and path"))
        }
        let id = (object["id"] as? String) ?? ""
        switch op {
        case "state":
            return .success(ControlRequest(method: "GET", path: "/api/v1/state"))
        case "fire", "release":
            guard let target = (object["target"] as? String)?.lowercased() else {
                return .failure(LightError("fire and release need a target"))
            }
            let collection: String
            switch target {
            case "cue", "cues": collection = "cues"
            case "playback", "playbacks": collection = "playbacks"
            case "button", "buttons": collection = "buttons"
            default: return .failure(LightError("Unknown target \(target)"))
            }
            return .success(ControlRequest(
                method: "POST",
                path: "/api/v1/\(collection)/\(op)",
                body: jsonData(["id": id]) ?? Data()
            ))
        case "fader":
            return .success(ControlRequest(
                method: "POST",
                path: "/api/v1/playbacks/fader",
                body: jsonData(levelFields(id, object["level"])) ?? Data()
            ))
        case "group":
            return .success(ControlRequest(
                method: "POST",
                path: "/api/v1/groups/master",
                body: jsonData(levelFields(id, object["level"])) ?? Data()
            ))
        case "blackout":
            var fields: [String: Any] = [:]
            if object["on"] != nil { fields["on"] = object["on"] as Any }
            return .success(ControlRequest(method: "POST", path: "/api/v1/blackout", body: jsonData(fields) ?? Data()))
        default:
            return .failure(LightError("Unknown op \(op)"))
        }
    }

    public static func state(_ engine: Engine) -> ControlState {
        let snaps = Dictionary(uniqueKeysWithValues: (engine.stream.latest?.playbacks ?? []).map { ($0.id, $0) })
        let playbacks = engine.show.playbacks.map { playback -> ControlPlayback in
            let snap = snaps[playback.id]
            let active = snap?.active == true && snap?.releasing != true
            return ControlPlayback(
                id: playback.id,
                name: playback.name,
                active: active,
                releasing: snap?.releasing == true,
                fader: snap?.fader ?? playback.fader,
                cueId: snap?.cueID,
                cueName: snap?.cueName,
                button: playback.button.rawValue
            )
        }
        let playbackByID = Dictionary(uniqueKeysWithValues: playbacks.map { ($0.id, $0) })
        let cues = engine.show.cues.map { cue -> ControlCue in
            let owners = engine.show.playbacks.filter { $0.cueIDs.contains(cue.id) }
            let owner = owners.first
            let number = owner.flatMap { playback -> Int? in
                guard let index = playback.cueIDs.firstIndex(of: cue.id) else { return nil }
                return index + 1
            }
            let active = owners.contains { playbackByID[$0.id]?.active == true && playbackByID[$0.id]?.cueId == cue.id }
            return ControlCue(id: cue.id, name: cue.name, number: number, playbackId: owner?.id, active: active)
        }
        var buttons: [ControlButton] = []
        for page in engine.show.pages {
            for frame in page.frames {
                if frame.kind == "frame" || frame.kind == "label" || frame.kind == "groupMaster" { continue }
                guard let playbackID = frame.playbackID, let playback = playbackByID[playbackID] else { continue }
                let mode = engine.show.playbacks.first { $0.id == playbackID }?.button.rawValue ?? playback.button
                buttons.append(ControlButton(
                    id: frame.id,
                    title: frame.title,
                    playbackId: playbackID,
                    page: page.id,
                    kind: frame.kind,
                    mode: mode,
                    active: playback.active,
                    level: playback.fader
                ))
            }
        }
        let groups = engine.show.groups.map { group in
            ControlGroup(id: group.id, name: group.name, master: engine.groupMasterLevel(group.id) ?? group.master)
        }
        return ControlState(
            blackout: engine.blackout,
            grandMaster: engine.grandMaster,
            page: engine.currentPage,
            cues: cues,
            playbacks: playbacks,
            buttons: buttons,
            groups: groups
        )
    }

    public static func stateData(_ engine: Engine) -> Data {
        encode(state(engine))
    }

    public static func stateEnvelope(_ engine: Engine) -> Data {
        stateEnvelope(body: stateData(engine))
    }

    public static func stateEnvelope(body: Data) -> Data {
        var data = Data("{\"type\":\"state\",\"state\":".utf8)
        data.append(body)
        data.append(contentsOf: [UInt8(ascii: "}")])
        return data
    }

    public static func resultEnvelope(status: Int, body: Data) -> Data {
        var data = Data("{\"type\":\"result\",\"status\":".utf8)
        data.append(Data(String(status).utf8))
        data.append(Data(",\"body\":".utf8))
        data.append(body)
        data.append(contentsOf: [UInt8(ascii: "}")])
        return data
    }

    private static func post(_ path: String, payload: Payload, query: [String: String], engine: Engine) throws -> ControlResponse? {
        if path == "/api/v1/blackout" {
            let on = payload.on ?? queryBool(query["on"]) ?? !engine.blackout
            engine.setBlackout(on)
            return ack(engine)
        }
        if path == "/api/v1/tempo" {
            if let source = payload.source, let kind = TempoClock.Kind(rawValue: source) {
                engine.setTempoSource(kind)
            }
            if payload.bpm != nil || payload.beat != nil {
                if payload.source == nil { engine.setTempoSource(.link) }
                engine.setLinkTempo(
                    bpm: payload.bpm ?? engine.tempo.link.bpm,
                    beat: payload.beat ?? engine.tempo.link.beat,
                    running: true
                )
            }
            if payload.tap == true { _ = engine.tapTempo() }
            if let sync = payload.sync { engine.syncTempo = sync }
            return ack(engine)
        }
        switch path {
        case "/api/v1/cues/fire":
            try ControlActions.fireCue(try identifier(payload, query), engine: engine)
            return ack(engine)
        case "/api/v1/cues/release":
            try ControlActions.releaseCue(try identifier(payload, query), engine: engine)
            return ack(engine)
        case "/api/v1/playbacks/fire":
            try ControlActions.firePlayback(try identifier(payload, query), engine: engine)
            return ack(engine)
        case "/api/v1/playbacks/release":
            try ControlActions.releasePlayback(try identifier(payload, query), engine: engine)
            return ack(engine)
        case "/api/v1/playbacks/fader":
            try ControlActions.setFader(try identifier(payload, query), try level(payload, query), engine: engine)
            return ack(engine)
        case "/api/v1/buttons/fire":
            try ControlActions.fireButton(try identifier(payload, query), engine: engine)
            return ack(engine)
        case "/api/v1/buttons/release":
            try ControlActions.releaseButton(try identifier(payload, query), engine: engine)
            return ack(engine)
        case "/api/v1/groups/master":
            try ControlActions.setGroupMaster(try identifier(payload, query), try level(payload, query), engine: engine)
            return ack(engine)
        default:
            break
        }
        let routes: [(String, (String) throws -> Void)] = [
            ("/api/v1/cues/:id/fire", { try ControlActions.fireCue($0, engine: engine) }),
            ("/api/v1/cues/:id/release", { try ControlActions.releaseCue($0, engine: engine) }),
            ("/api/v1/playbacks/:id/fire", { try ControlActions.firePlayback($0, engine: engine) }),
            ("/api/v1/playbacks/:id/release", { try ControlActions.releasePlayback($0, engine: engine) }),
            ("/api/v1/buttons/:id/fire", { try ControlActions.fireButton($0, engine: engine) }),
            ("/api/v1/buttons/:id/release", { try ControlActions.releaseButton($0, engine: engine) }),
        ]
        for (pattern, run) in routes {
            if let params = RouteMatch.match(pattern: pattern, path: path), let id = params["id"], !id.isEmpty {
                try run(id)
                return ack(engine)
            }
        }
        if let params = RouteMatch.match(pattern: "/api/v1/playbacks/:id/fader", path: path), let id = params["id"] {
            try ControlActions.setFader(id, try level(payload, query), engine: engine)
            return ack(engine)
        }
        if let params = RouteMatch.match(pattern: "/api/v1/groups/:id/master", path: path), let id = params["id"] {
            try ControlActions.setGroupMaster(id, try level(payload, query), engine: engine)
            return ack(engine)
        }
        return nil
    }

    private static func identifier(_ payload: Payload, _ query: [String: String]) throws -> String {
        let id = payload.id ?? query["id"] ?? ""
        let trimmed = id.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw LightError("Missing id") }
        return trimmed
    }

    private static func level(_ payload: Payload, _ query: [String: String]) throws -> Double {
        let raw = payload.level ?? query["level"].flatMap(Double.init)
        guard let raw else { throw LightError("Missing level") }
        guard raw >= 0, raw <= 1 else { throw LightError("Level must be between 0 and 1") }
        return raw
    }

    private static func queryBool(_ text: String?) -> Bool? {
        guard let text else { return nil }
        return !["0", "false", "off", "no"].contains(text.lowercased())
    }

    public static func triggers(_ engine: Engine) -> ControlTriggerList {
        ControlTriggerList(
            midi: engine.triggers.midi.map { binding in
                ControlMIDIMap(
                    channel: binding.channel,
                    action: binding.action.rawValue,
                    target: binding.playbackID ?? binding.cueName ?? binding.livePage.map(String.init) ?? "",
                    summary: MIDIBindingText.line(binding)
                )
            },
            osc: engine.show.settings.oscTriggers,
            tempoSource: engine.tempo.kind.rawValue,
            bpm: engine.tapBPM,
            beat: engine.tempo.activeBeat,
            syncEffects: engine.syncTempo,
            linkAvailable: LinkTempoSource.sdkVendored,
            linkNote: LinkTempoSource.unavailableReason,
            midiSource: engine.show.settings.midiInputSource
        )
    }

    private static func ack(_ engine: Engine) -> ControlResponse {
        ok(Ack(ok: true, state: state(engine)))
    }

    private static func indexDocument() -> IndexBits {
        IndexBits(websocket: eventsPath, hint: "Local control API. Bind is 127.0.0.1.")
    }

    private static func splitQuery(_ path: String) -> (path: String, query: [String: String]) {
        guard let mark = path.firstIndex(of: "?") else { return (path, [:]) }
        let bare = String(path[..<mark])
        let queryText = String(path[path.index(after: mark)...])
        var query: [String: String] = [:]
        for piece in queryText.split(separator: "&") {
            let parts = piece.split(separator: "=", maxSplits: 1).map(String.init)
            guard let key = parts.first, !key.isEmpty else { continue }
            query[key] = parts.count > 1 ? parts[1] : ""
        }
        return (bare, query)
    }

    private static func stripSlash(_ path: String) -> String {
        guard path.count > 1, path.hasSuffix("/") else { return path }
        return String(path.dropLast())
    }

    private static func ok<T: Encodable>(_ value: T) -> ControlResponse {
        ControlResponse(status: 200, body: encode(value))
    }

    private static func fail(_ status: Int, _ message: String) -> ControlResponse {
        ControlResponse(status: status, body: encode(Failure(ok: false, error: message)))
    }

    private static func encode<T: Encodable>(_ value: T) -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return (try? encoder.encode(value)) ?? Data("{\"ok\":false,\"error\":\"encode\"}".utf8)
    }

    private static func levelFields(_ id: String, _ level: Any?) -> [String: Any] {
        var fields: [String: Any] = ["id": id]
        if let level { fields["level"] = level }
        return fields
    }

    private static func jsonData(_ value: Any?) -> Data? {
        guard let value, JSONSerialization.isValidJSONObject(value) else {
            if let fields = value as? [String: Any] {
                return try? JSONSerialization.data(withJSONObject: fields)
            }
            return nil
        }
        return try? JSONSerialization.data(withJSONObject: value)
    }
}

/// Engine commands shared by the HTTP router and the OSC trigger path.
enum ControlActions {
    static func fireCue(_ raw: String, engine: Engine) throws {
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { throw LightError("Missing cue") }
        guard !cueIDs(matching: name, engine: engine).isEmpty else { throw LightError("No cue named \(name)") }
        try engine.goCue(named: name)
    }

    static func releaseCue(_ raw: String, engine: Engine) throws {
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { throw LightError("Missing cue") }
        let matches = cueIDs(matching: name, engine: engine)
        guard !matches.isEmpty else { throw LightError("No cue named \(name)") }
        let running = (engine.stream.latest?.playbacks ?? []).filter { snap in
            guard let cueID = snap.cueID, matches.contains(cueID) else { return false }
            return snap.active || snap.releasing
        }
        for snap in running {
            try engine.release(snap.id)
        }
    }

    static func firePlayback(_ raw: String, engine: Engine) throws {
        guard let id = engine.playbackID(matching: raw) else { throw LightError("Unknown playback \(raw)") }
        try engine.go(id)
    }

    static func releasePlayback(_ raw: String, engine: Engine) throws {
        guard let id = engine.playbackID(matching: raw) else { throw LightError("Unknown playback \(raw)") }
        try engine.release(id)
    }

    static func setFader(_ raw: String, _ value: Double, engine: Engine) throws {
        guard let id = engine.playbackID(matching: raw) else { throw LightError("Unknown playback \(raw)") }
        try engine.setFader(id, value)
    }

    static func fireButton(_ raw: String, engine: Engine) throws {
        guard let id = playbackID(forButton: raw, engine: engine) else { throw LightError("Unknown button \(raw)") }
        try engine.press(id, down: true)
    }

    static func releaseButton(_ raw: String, engine: Engine) throws {
        guard let id = playbackID(forButton: raw, engine: engine) else { throw LightError("Unknown button \(raw)") }
        let mode = engine.show.playbacks.first { $0.id == id }?.button ?? .go
        switch mode {
        case .flash, .temp:
            try engine.press(id, down: false)
        case .go, .toggle:
            try engine.release(id)
        }
    }

    static func setGroupMaster(_ raw: String, _ value: Double, engine: Engine) throws {
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let id = engine.show.groups.first { $0.id == name }?.id
            ?? engine.show.groups.first { $0.name.lowercased() == name.lowercased() }?.id
        guard let id else { throw LightError("Unknown group \(raw)") }
        engine.setGroupMaster(id, value)
    }

    static func playbackID(forButton raw: String, engine: Engine) -> String? {
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return nil }
        for page in engine.show.pages {
            if let frame = page.frames.first(where: { $0.id == name }), let playbackID = frame.playbackID {
                return playbackID
            }
        }
        if let playbackID = engine.playbackID(matching: name) { return playbackID }
        let titled = engine.show.pages.flatMap(\.frames).filter {
            $0.title.compare(name, options: .caseInsensitive) == .orderedSame && $0.playbackID != nil
        }
        if titled.count == 1 { return titled[0].playbackID }
        return nil
    }

    private static func cueIDs(matching name: String, engine: Engine) -> Set<String> {
        var ids = Set(engine.show.cues.filter { $0.id == name || $0.name == name }.map(\.id))
        if let slash = name.firstIndex(of: "/") {
            let left = String(name[..<slash])
            let right = String(name[name.index(after: slash)...])
            for playback in engine.show.playbacks where playback.id == left || playback.name == left {
                for cueID in playback.cueIDs {
                    guard let cue = engine.show.cues.first(where: { $0.id == cueID }) else { continue }
                    if cue.id == right || cue.name == right { ids.insert(cue.id) }
                }
            }
        }
        return ids
    }
}

private struct Ack: Encodable {
    var ok: Bool
    var state: ControlState
}

private struct Failure: Encodable {
    var ok: Bool
    var error: String
}

private struct IndexBits: Encodable {
    var name: String = "Lighting App"
    var websocket: String
    var hint: String
    var endpoints: [String] = ControlRouter.endpoints
}

public struct ControlMIDIMap: Codable, Equatable {
    public var channel: Int
    public var action: String
    public var target: String
    public var summary: String

    public init(channel: Int, action: String, target: String, summary: String) {
        self.channel = channel
        self.action = action
        self.target = target
        self.summary = summary
    }
}

public struct ControlTriggerList: Codable, Equatable {
    public var midi: [ControlMIDIMap]
    public var osc: OSCTriggerAddresses
    public var tempoSource: String
    public var bpm: Double
    public var beat: Double
    public var syncEffects: Bool
    public var linkAvailable: Bool
    public var linkNote: String
    public var midiSource: String

    public init(
        midi: [ControlMIDIMap],
        osc: OSCTriggerAddresses,
        tempoSource: String,
        bpm: Double,
        beat: Double,
        syncEffects: Bool,
        linkAvailable: Bool,
        linkNote: String,
        midiSource: String
    ) {
        self.midi = midi
        self.osc = osc
        self.tempoSource = tempoSource
        self.bpm = bpm
        self.beat = beat
        self.syncEffects = syncEffects
        self.linkAvailable = linkAvailable
        self.linkNote = linkNote
        self.midiSource = midiSource
    }
}

private struct Payload {
    var id: String?
    var level: Double?
    var on: Bool?
    var source: String?
    var tap: Bool?
    var bpm: Double?
    var beat: Double?
    var sync: Bool?

    init(_ data: Data) {
        guard !data.isEmpty,
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return }
        if let id = object["id"] as? String { self.id = id }
        self.level = Self.number(object["level"])
        self.on = Self.bool(object["on"])
        if let source = object["source"] as? String { self.source = source }
        self.tap = Self.bool(object["tap"])
        self.bpm = Self.number(object["bpm"])
        self.beat = Self.number(object["beat"])
        self.sync = Self.bool(object["sync"])
    }

    private static func number(_ value: Any?) -> Double? {
        switch value {
        case let number as Double: return number
        case let number as Int: return Double(number)
        case let text as String: return Double(text)
        case let number as NSNumber: return number.doubleValue
        default: return nil
        }
    }

    private static func bool(_ value: Any?) -> Bool? {
        switch value {
        case let flag as Bool: return flag
        case let number as Int: return number != 0
        case let number as Double: return number >= 0.5
        case let text as String: return !["0", "false", "off", "no"].contains(text.lowercased())
        case let number as NSNumber:
            return number.intValue != 0
        default: return nil
        }
    }
}
