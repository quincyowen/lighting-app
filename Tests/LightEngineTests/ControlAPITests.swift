import XCTest
import Foundation
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif
@testable import LightEngine

final class ControlAPITests: XCTestCase {
    func testListsAndFiresCuesPlaybacksAndButtons() throws {
        let engine = try controlEngine()
        let cues = try decode([ControlCue].self, ControlRouter.handle(get("/api/v1/cues"), engine: engine))
        XCTAssertEqual(cues.map(\.id), ["intro", "outro"])
        XCTAssertEqual(cues[0].number, 1)
        XCTAssertFalse(cues[0].active)

        let fired = try ack(ControlRouter.handle(post("/api/v1/cues/intro/fire"), engine: engine))
        XCTAssertTrue(fired.state.cues.first { $0.id == "intro" }?.active == true)
        XCTAssertEqual(fired.state.playbacks.first { $0.id == "look" }?.cueName, "Intro")
        XCTAssertTrue(fired.state.buttons.first { $0.id == "btn-look" }?.active == true)

        _ = try ack(ControlRouter.handle(post("/api/v1/cues/release", #"{"id":"Intro"}"#), engine: engine))
        XCTAssertFalse(try state(engine).cues.contains { $0.active })

        _ = try ack(ControlRouter.handle(post("/api/v1/playbacks/fire", #"{"id":"Look"}"#), engine: engine))
        XCTAssertTrue(try state(engine).playbacks.first { $0.id == "look" }?.active == true)
        _ = try ack(ControlRouter.handle(post("/api/v1/playbacks/look/release"), engine: engine))
        XCTAssertFalse(try state(engine).playbacks.first { $0.id == "look" }?.active == true)

        _ = try ack(ControlRouter.handle(post("/api/v1/buttons/btn-look/fire"), engine: engine))
        XCTAssertTrue(try state(engine).buttons[0].active)
        _ = try ack(ControlRouter.handle(post("/api/v1/buttons/release", #"{"id":"Look"}"#), engine: engine))
        XCTAssertFalse(try state(engine).buttons[0].active)

        _ = try ack(ControlRouter.handle(post("/api/v1/buttons/bump/fire"), engine: engine))
        XCTAssertTrue(try playback(engine, "bump").active)
        _ = try ack(ControlRouter.handle(post("/api/v1/buttons/bump/release"), engine: engine))
        XCTAssertFalse(try playback(engine, "bump").active)
    }

    func testFaderGroupMasterAndBlackout() throws {
        let engine = try controlEngine()
        let faded = try ack(ControlRouter.handle(post("/api/v1/playbacks/look/fader?level=0.4"), engine: engine))
        XCTAssertEqual(faded.state.playbacks.first { $0.id == "look" }?.fader ?? -1, 0.4, accuracy: 0.0001)

        let mastered = try ack(ControlRouter.handle(post("/api/v1/groups/master", #"{"id":"Front","level":0.25}"#), engine: engine))
        XCTAssertEqual(mastered.state.groups[0].master, 0.25, accuracy: 0.0001)
        XCTAssertEqual(engine.groupMasterLevel("front") ?? -1, 0.25, accuracy: 0.0001)

        let on = try ack(ControlRouter.handle(post("/api/v1/blackout", #"{"on":true}"#), engine: engine))
        XCTAssertTrue(on.state.blackout)
        let toggled = try ack(ControlRouter.handle(post("/api/v1/blackout"), engine: engine))
        XCTAssertFalse(toggled.state.blackout)

        XCTAssertEqual(ControlRouter.handle(post("/api/v1/playbacks/look/fader", #"{"level":2}"#), engine: engine).status, 400)
        XCTAssertEqual(ControlRouter.handle(post("/api/v1/cues/fire", #"{"id":"missing"}"#), engine: engine).status, 404)
        XCTAssertEqual(ControlRouter.handle(post("/api/v1/groups/nope/master", #"{"level":1}"#), engine: engine).status, 404)
        XCTAssertEqual(ControlRouter.handle(get("/nope"), engine: engine).status, 404)
    }

    func testStateRoundTripAndIndex() throws {
        let engine = try controlEngine()
        let encoded = ControlRouter.stateData(engine)
        let decoded = try JSONDecoder().decode(ControlState.self, from: encoded)
        XCTAssertEqual(decoded, ControlRouter.state(engine))
        XCTAssertEqual(decoded.page, 1)
        XCTAssertEqual(decoded.grandMaster, 1)
        let index = ControlRouter.handle(get("/api/v1"), engine: engine)
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: index.body) as? [String: Any])
        let endpoints = try XCTUnwrap(object["endpoints"] as? [String])
        XCTAssertTrue(endpoints.contains("POST /api/v1/blackout"))
        XCTAssertEqual(object["websocket"] as? String, ControlRouter.eventsPath)
    }

    func testSocketTextAndAuth() throws {
        let fire = try ControlRouter.request(fromSocketText: #"{"op":"fire","target":"cue","id":"intro"}"#).get()
        XCTAssertEqual(fire.method, "POST")
        XCTAssertEqual(fire.path, "/api/v1/cues/fire")
        let fader = try ControlRouter.request(fromSocketText: #"{"op":"fader","id":"look","level":0.5}"#).get()
        XCTAssertEqual(fader.path, "/api/v1/playbacks/fader")
        XCTAssertThrowsError(try ControlRouter.request(fromSocketText: "[]").get())

        let engine = try controlEngine()
        let denied = ControlRouter.handle(post("/api/v1/blackout", #"{"on":true}"#), engine: engine, token: "desk-test")
        XCTAssertEqual(denied.status, 401)
        var allowed = post("/api/v1/blackout", #"{"on":true}"#)
        allowed.headers["authorization"] = "Bearer desk-test"
        XCTAssertEqual(ControlRouter.handle(allowed, engine: engine, token: "desk-test").status, 200)
        XCTAssertTrue(engine.blackout)
    }

    func testOSCButtonsGroupsAndCueRelease() throws {
        let engine = try controlEngine()
        try engine.handleOSC(OSC.encode(OSCMessage(address: "/light/playback/look/go")))
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "look" }?.cueName, "Intro")
        try engine.handleOSC(OSC.encode(OSCMessage(address: "/light/cue/intro/release")))
        XCTAssertFalse(engine.stream.latest?.playbacks.first { $0.id == "look" }?.active == true)

        try engine.handleOSC(OSC.encode(OSCMessage(address: "/light/button/btn-look/fire")))
        XCTAssertTrue(engine.stream.latest?.playbacks.first { $0.id == "look" }?.active == true)
        try engine.handleOSC(OSC.encode(OSCMessage(address: "/light/button/look/release")))
        XCTAssertFalse(engine.stream.latest?.playbacks.first { $0.id == "look" }?.active == true)

        try engine.handleOSC(OSC.encode(OSCMessage(address: "/light/group/front/master", arguments: [.float(0.2)])))
        XCTAssertEqual(engine.groupMasterLevel("front") ?? -1, 0.2, accuracy: 0.001)
        try engine.handleOSC(OSC.encode(OSCMessage(address: "/light/blackout", arguments: [.int(1)])))
        XCTAssertTrue(engine.blackout)
    }

    func testServerRejectsPublicBindAndServesLocalhost() throws {
        let refused = ControlServer(host: "0.0.0.0", port: 9) { _ in ControlResponse(status: 200, body: Data()) }
        XCTAssertThrowsError(try refused.start())

        let engine = try controlEngine()
        let server = ControlServer(engine: engine, port: 0)
        try server.start()
        defer { server.stop() }
        XCTAssertGreaterThan(server.port, 0)

        let listed = try exchange(port: server.port, request: "GET /api/v1/playbacks HTTP/1.1\r\nHost: 127.0.0.1\r\nConnection: close\r\n\r\n")
        XCTAssertEqual(listed.status, 200)
        XCTAssertTrue(listed.body.contains("\"id\":\"look\""))

        let body = #"{"id":"intro"}"#
        let fired = try exchange(
            port: server.port,
            request: "POST /api/v1/cues/fire HTTP/1.1\r\nHost: 127.0.0.1\r\nContent-Length: \(body.utf8.count)\r\nConnection: close\r\n\r\n\(body)"
        )
        XCTAssertEqual(fired.status, 200)
        XCTAssertTrue(fired.body.contains("\"active\":true"))
        XCTAssertEqual(engine.stream.latest?.playbacks.first { $0.id == "look" }?.cueID, "intro")
    }

    func testWebSocketPushesStateAndRunsCommands() throws {
        let engine = try controlEngine()
        let server = ControlServer(engine: engine, port: 0)
        try server.start()
        defer { server.stop() }
        let fd = try connectLocal(server.port)
        defer { close(fd) }
        let key = "dGhlIHNhbXBsZSBub25jZQ=="
        let upgrade = "GET /api/v1/events HTTP/1.1\r\nHost: 127.0.0.1\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Key: \(key)\r\n\r\n"
        try sendAll(fd, upgrade)
        let opened = try readUntil(fd, needle: "\r\n\r\n")
        XCTAssertTrue(opened.text.hasPrefix("HTTP/1.1 101"))
        XCTAssertTrue(opened.text.contains(WebSocketHandshake.acceptKey(key)))

        var pending = opened.rest
        let hello = try nextFrame(fd, pending: &pending)
        let helloText = String(bytes: hello.payload, encoding: .utf8) ?? ""
        XCTAssertTrue(helloText.contains("\"type\":\"state\""))

        try sendAll(fd, Data(maskedText(#"{"op":"blackout","on":true}"#)))
        let reply = try nextFrame(fd, pending: &pending)
        let replyText = String(bytes: reply.payload, encoding: .utf8) ?? ""
        XCTAssertTrue(replyText.contains("\"type\":\"result\""))
        XCTAssertTrue(replyText.contains("\"blackout\":true"))
        XCTAssertTrue(engine.blackout)
    }
}

private func controlEngine() throws -> Engine {
    let type = FixtureType(id: "dim", name: "Dim", modes: [
        FixtureMode(id: "m", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
    ])
    let show = Show(
        name: "Control",
        fixtureTypes: [type],
        fixtures: [Fixture(id: "f", typeID: "dim", modeID: "m", universe: 1, address: 1)],
        groups: [Group(id: "front", name: "Front", fixtureIDs: ["f"])],
        cues: [
            Cue(id: "intro", name: "Intro", fixtureValues: ["f": ["dimmer": CueCell(value: 1)]]),
            Cue(id: "outro", name: "Outro", fixtureValues: ["f": ["dimmer": CueCell(value: 0)]]),
        ],
        playbacks: [
            Playback(id: "look", name: "Look", priority: 10, cueIDs: ["intro", "outro"], button: .toggle),
            Playback(id: "bump", name: "Bump", priority: 20, cueIDs: ["intro"], button: .flash),
        ],
        pages: [Page(id: 1, name: "Main", playbackIDs: ["look", "bump"], frames: [
            LiveFrame(id: "btn-look", title: "Look", kind: "button", playbackID: "look"),
        ])]
    )
    return try Engine(show: show)
}

private func get(_ path: String) -> ControlRequest {
    ControlRequest(method: "GET", path: path)
}

private func post(_ path: String, _ json: String = "") -> ControlRequest {
    ControlRequest(method: "POST", path: path, body: Data(json.utf8))
}

private func decode<T: Decodable>(_ type: T.Type, _ response: ControlResponse) throws -> T {
    XCTAssertEqual(response.status, 200, String(data: response.body, encoding: .utf8) ?? "")
    return try JSONDecoder().decode(type, from: response.body)
}

private struct AckBody: Decodable {
    var ok: Bool
    var state: ControlState
}

private func ack(_ response: ControlResponse) throws -> AckBody {
    let body = try decode(AckBody.self, response)
    XCTAssertTrue(body.ok)
    return body
}

private func state(_ engine: Engine) throws -> ControlState {
    try JSONDecoder().decode(ControlState.self, from: ControlRouter.stateData(engine))
}

private func playback(_ engine: Engine, _ id: String) throws -> ControlPlayback {
    try XCTUnwrap(state(engine).playbacks.first { $0.id == id })
}

private struct Exchange {
    var status: Int
    var body: String
}

private func exchange(port: Int, request: String) throws -> Exchange {
    let fd = try connectLocal(port)
    defer { close(fd) }
    try sendAll(fd, request)
    let text = try readAvailable(fd)
    guard let line = text.split(separator: "\r\n", maxSplits: 1).first else {
        throw LightError("empty response")
    }
    let parts = line.split(separator: " ")
    let status = parts.count > 1 ? Int(parts[1]) ?? 0 : 0
    let body = text.components(separatedBy: "\r\n\r\n").dropFirst().joined(separator: "\r\n\r\n")
    return Exchange(status: status, body: body)
}

private struct Opened {
    var text: String
    var rest: [UInt8]
}

private func readUntil(_ fd: Int32, needle: String) throws -> Opened {
    let raw = try readBytes(fd, until: Array(needle.utf8))
    guard let range = Data(raw).range(of: Data(needle.utf8)) else { throw LightError("header not found") }
    let head = String(data: raw.subdata(in: 0..<range.upperBound), encoding: .utf8) ?? ""
    return Opened(text: head, rest: [UInt8](raw.suffix(from: range.upperBound)))
}

private func nextFrame(_ fd: Int32, pending: inout [UInt8]) throws -> WebSocketFrame.Frame {
    let deadline = Date().addingTimeInterval(2)
    while Date() < deadline {
        if let decoded = WebSocketFrame.decode(pending) {
            pending.removeFirst(decoded.consumed)
            if decoded.frame.opcode == WebSocketFrame.text { return decoded.frame }
            continue
        }
        pending.append(contentsOf: try readSome(fd))
    }
    throw LightError("timed out waiting for a websocket frame")
}

private func maskedText(_ text: String) -> [UInt8] {
    let payload = [UInt8](text.utf8)
    let mask: [UInt8] = [9, 8, 7, 6]
    var frame: [UInt8] = [0x81, UInt8(payload.count) | 0x80]
    frame.append(contentsOf: mask)
    for (index, byte) in payload.enumerated() {
        frame.append(byte ^ mask[index % 4])
    }
    return frame
}

private func connectLocal(_ port: Int) throws -> Int32 {
    #if canImport(Darwin)
    let fd = socket(AF_INET, SOCK_STREAM, 0)
    #else
    let fd = socket(AF_INET, Int32(SOCK_STREAM.rawValue), 0)
    #endif
    if fd < 0 { throw LightError("socket failed") }
    var address = sockaddr_in()
    address.sin_family = sa_family_t(AF_INET)
    address.sin_port = in_port_t(UInt16(port)).bigEndian
    address.sin_addr = in_addr(s_addr: inet_addr("127.0.0.1"))
    let connected = withUnsafePointer(to: &address) { pointer in
        pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { rebound in
            connect(fd, rebound, socklen_t(MemoryLayout<sockaddr_in>.size))
        }
    }
    if connected != 0 {
        close(fd)
        throw LightError("connect failed: \(String(cString: strerror(errno)))")
    }
    return fd
}

private func sendAll(_ fd: Int32, _ text: String) throws {
    try sendAll(fd, Data(text.utf8))
}

private func sendAll(_ fd: Int32, _ data: Data) throws {
    try data.withUnsafeBytes { raw in
        guard let base = raw.baseAddress else { return }
        var sent = 0
        while sent < raw.count {
            let count = send(fd, base.advanced(by: sent), raw.count - sent, 0)
            if count < 0 { throw LightError("send failed") }
            sent += count
        }
    }
}

private func readAvailable(_ fd: Int32) throws -> String {
    var data = Data()
    let deadline = Date().addingTimeInterval(2)
    while Date() < deadline {
        let chunk = try readSome(fd)
        if chunk.isEmpty { continue }
        data.append(contentsOf: chunk)
        if data.contains(13), data.contains(10), let text = String(data: data, encoding: .utf8), text.contains("\r\n\r\n") {
            if let length = contentLength(text), data.count >= headerEnd(data) + length { break }
        }
    }
    return String(data: data, encoding: .utf8) ?? ""
}

private func readBytes(_ fd: Int32, until needle: [UInt8]) throws -> Data {
    var data = Data()
    let deadline = Date().addingTimeInterval(2)
    while Date() < deadline {
        if data.range(of: Data(needle)) != nil { return data }
        data.append(contentsOf: try readSome(fd))
    }
    if data.range(of: Data(needle)) != nil { return data }
    throw LightError("timed out")
}

private func readSome(_ fd: Int32) throws -> [UInt8] {
    var item = pollfd(fd: fd, events: Int16(POLLIN), revents: 0)
    let waited = poll(&item, 1, 200)
    if waited <= 0 { return [] }
    var storage = [UInt8](repeating: 0, count: 8192)
    let count = storage.withUnsafeMutableBytes { raw -> Int in
        guard let base = raw.baseAddress else { return -1 }
        return recv(fd, base, raw.count, 0)
    }
    if count <= 0 { return [] }
    return Array(storage.prefix(count))
}

private func contentLength(_ head: String) -> Int? {
    for line in head.components(separatedBy: "\r\n") {
        let parts = line.split(separator: ":", maxSplits: 1).map { $0.trimmingCharacters(in: .whitespaces) }
        if parts.count == 2, parts[0].lowercased() == "content-length" { return Int(parts[1]) }
    }
    return nil
}

private func headerEnd(_ data: Data) -> Int {
    guard let range = data.range(of: Data("\r\n\r\n".utf8)) else { return data.count }
    return range.upperBound
}
