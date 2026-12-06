import Foundation
import LightEngine
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

private var keepRunning = true
private let onSignal: @convention(c) (Int32) -> Void = { _ in
    keepRunning = false
}

private struct Invocation {
    var command = ""
    var positionals: [String] = []
    var options: [String: String] = [:]
    var flags: Set<String> = []
}

@main
enum LightCtl {
    static func main() {
        signal(SIGINT, onSignal)
        signal(SIGTERM, onSignal)
        signal(SIGPIPE, SIG_IGN)
        let invocation = parse(CommandLine.arguments.dropFirst())
        do {
            switch invocation.command {
            case "help", "--help", "-h", "":
                print(helpText)
            case "dump":
                try dump(invocation)
            case "run":
                try run(invocation)
            case "discover":
                try discover(invocation)
            case "import-ofl":
                try importFixture(invocation, kind: .ofl)
            case "import-lightkey":
                if invocation.positionals.first?.lowercased().hasSuffix(".lightkeyproj") == true {
                    try importLightkeyProject(invocation)
                } else {
                    try importFixture(invocation, kind: .lightkey)
                }
            case "mcp":
                try mcp(invocation)
            default:
                fputs("Unknown command \(invocation.command)\n\n\(helpText)\n", stderr)
                exit(1)
            }
        } catch {
            fputs("\(error)\n", stderr)
            exit(1)
        }
    }
}

private enum ImportKind { case ofl, lightkey }

private func dump(_ invocation: Invocation) throws {
    let show = try loadShow(invocation)
    let engine = try Engine(show: show)
    engine.time = 0
    try engine.start()
    print(engine.stageReport())
}

private func discover(_ invocation: Invocation) throws {
    let host = invocation.options["ip"] ?? "255.255.255.255"
    let seconds = Double(invocation.options["seconds"] ?? "2") ?? 2
    fputs("ArtPoll \(host) for \(seconds)s\n", stderr)
    let nodes = try ArtNetDiscovery.poll(host: host, timeout: seconds)
    if nodes.isEmpty {
        print("No Art-Net nodes replied.")
        return
    }
    for node in nodes {
        print("\(node.ip)  \(node.shortName)  \(node.longName)  ports \(node.portCount)")
    }
}

private func importFixture(_ invocation: Invocation, kind: ImportKind) throws {
    guard let path = invocation.positionals.first else {
        throw LightError("Give a fixture file to import")
    }
    let data = try Data(contentsOf: URL(fileURLWithPath: path))
    let type: FixtureType
    switch kind {
    case .ofl:
        type = try FixtureImport.openFixtureLibrary(data, id: invocation.options["id"])
    case .lightkey:
        type = try FixtureImport.lightkeyTable(data, id: invocation.options["id"])
    }
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    let encoded = try encoder.encode(type)
    print(String(data: encoded, encoding: .utf8) ?? "")
}

/// `lightctl import-lightkey <file.lightkeyproj> [out.json]` writes a show file and prints the import summary.
private func importLightkeyProject(_ invocation: Invocation) throws {
    guard let path = invocation.positionals.first else {
        throw LightError("Give a .lightkeyproj file to import")
    }
    let url = URL(fileURLWithPath: path)
    let data = try Data(contentsOf: url)
    guard case .show(let show, let report) = try ShowImport.importData(data, filename: url.lastPathComponent) else {
        throw LightError("\(url.lastPathComponent) is not a Lightkey project")
    }
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    let encoded = try encoder.encode(show)
    if invocation.positionals.count > 1 {
        try encoded.write(to: URL(fileURLWithPath: invocation.positionals[1]))
        print(report.logText)
    } else {
        print(String(data: encoded, encoding: .utf8) ?? "")
        fputs(report.logText + "\n", stderr)
    }
}

private func mcp(_ invocation: Invocation) throws {
    setvbuf(stdout, nil, _IONBF, 0)
    let show = try loadShow(invocation)
    let protocolName = (invocation.options["protocol"] ?? "loopback").lowercased()
    let output = try makeOutput(protocolName, invocation, show)
    let engine = try Engine(show: show, output: output)
    engine.time = 0
    try engine.start()
    let readOnly = invocation.flags.contains("read-only")
    let lock = NSLock()
    MCPToolRegistry.showPath = invocation.positionals.first
    let server = MCPToolRegistry.server(engine: engine, readOnly: readOnly, lock: lock)
    let http = try startHTTP(invocation, server: server)
    defer {
        http?.stop()
        output.close()
    }
    if let http {
        fputs("MCP Streamable HTTP at \(http.url)\(readOnly ? " (read-only)" : "").\n", stderr)
    }
    fputs("MCP server for \(show.name) on stdio (\(protocolName)\(readOnly ? ", read-only" : "")). One JSON-RPC message per line.\n", stderr)
    var buffer = Data()
    var open = true
    let started = Date()
    let frame = show.settings.refreshHz > 0 ? 1.0 / show.settings.refreshHz : 1.0 / 44.0
    while keepRunning && (open || http != nil) {
        lock.lock()
        engine.time = Date().timeIntervalSince(started)
        engine.tick()
        lock.unlock()
        if open {
            if let line = readLine(timeout: frame, buffer: &buffer, open: &open), let reply = server.handle(line) {
                print(reply)
                fflush(stdout)
            }
        } else {
            var pollItem = pollfd(fd: -1, events: 0, revents: 0)
            _ = poll(&pollItem, 0, Int32(max(1, frame * 1000)))
        }
    }
}

private func startHTTP(_ invocation: Invocation, server: MCPServer) throws -> MCPHTTPServer? {
    let port: Int
    if let text = invocation.options["http"] {
        guard let parsed = Int(text), (0...65535).contains(parsed) else {
            throw LightError("--http needs a port from 0 to 65535")
        }
        port = parsed
    } else if invocation.flags.contains("http") {
        port = MCPHTTPServer.defaultPort
    } else {
        return nil
    }
    return try MCPHTTPServer.start(server: server, port: port)
}

private func run(_ invocation: Invocation) throws {
    let show = try loadShow(invocation)
    let protocolName = (invocation.options["protocol"] ?? "loopback").lowercased()
    let fps = Double(invocation.options["fps"] ?? "") ?? show.settings.refreshHz
    let seconds = invocation.options["seconds"].flatMap(Double.init)
    let output = try makeOutput(protocolName, invocation, show)
    let engine = try Engine(show: show, output: output)
    engine.time = 0
    try engine.start()
    let gate = NSLock()
    let control = try startControl(invocation, engine: engine, gate: gate)
    defer { control?.stop() }
    fputs("Running \(show.name) via \(protocolName) at \(fps) Hz. \(helpHint)\n", stderr)
    fputs(engine.stageReport() + "\n", stderr)

    var script = (invocation.options["commands"] ?? "")
        .split(separator: ";")
        .map { $0.trimmingCharacters(in: .whitespaces) }
        .filter { !$0.isEmpty }
    var stdinBuffer = Data()
    var stdinOpen = true
    var holdUntil: Date?
    let started = Date()
    var lastStatus = started
    let frame = fps > 0 ? 1.0 / fps : 1.0 / 44.0

    while keepRunning {
        let now = Date()
        if let seconds, now.timeIntervalSince(started) >= seconds { break }
        gate.lock()
        engine.time = now.timeIntervalSince(started)
        engine.tick()
        let ticked = ControlRouter.stateEnvelope(engine)
        gate.unlock()
        control?.publish(ticked)

        if let hold = holdUntil, now < hold {
            // A scripted sleep is waiting. Keep refreshing output.
        } else {
            holdUntil = nil
            if !script.isEmpty {
                let line = script.removeFirst()
                if line.hasPrefix("sleep") {
                    let amount = Double(line.split(separator: " ").dropFirst().first ?? "1") ?? 1
                    holdUntil = Date().addingTimeInterval(amount)
                } else if !runLine(line, engine: engine, gate: gate, control: control) {
                    break
                }
            }
        }

        if stdinOpen {
            if let line = readLine(timeout: frame, buffer: &stdinBuffer, open: &stdinOpen) {
                if !runLine(line, engine: engine, gate: gate, control: control) { break }
            }
        } else {
            var pollItem = pollfd(fd: -1, events: 0, revents: 0)
            _ = poll(&pollItem, 0, Int32(frame * 1000))
        }

        if now.timeIntervalSince(lastStatus) >= 1 {
            lastStatus = now
            let active = engine.stream.latest?.playbacks
                .filter(\.active)
                .map { "\($0.name):\($0.cueName ?? "-")" }
                .joined(separator: "  ") ?? ""
            fputs(String(format: "t=%.1fs  %@\n", engine.time, active.isEmpty ? "no active playbacks" : active), stderr)
        }
    }
    output.close()
}

private func startControl(_ invocation: Invocation, engine: Engine, gate: NSLock) throws -> ControlServer? {
    if invocation.flags.contains("no-control") { return nil }
    let port = Int(invocation.options["control-port"] ?? "") ?? ControlServer.defaultPort
    let server = ControlServer(port: port) { request in
        gate.lock()
        defer { gate.unlock() }
        return ControlRouter.handle(request, engine: engine)
    }
    try server.start()
    fputs("Control http://127.0.0.1:\(server.port)  ws://127.0.0.1:\(server.port)\(ControlRouter.eventsPath)\n", stderr)
    return server
}

@discardableResult
private func runLine(_ line: String, engine: Engine, gate: NSLock, control: ControlServer?) -> Bool {
    gate.lock()
    let keep = handle(line, engine: engine)
    let event = ControlRouter.stateEnvelope(engine)
    gate.unlock()
    control?.publish(event)
    return keep
}

@discardableResult
private func handle(_ line: String, engine: Engine) -> Bool {
    let parts = line.split(whereSeparator: \.isWhitespace).map(String.init)
    guard let verb = parts.first?.lowercased() else { return true }
    do {
        switch verb {
        case "quit", "exit", "q":
            return false
        case "go":
            try engine.go(try arg(parts, 1, "playback"))
        case "back":
            try engine.back(try arg(parts, 1, "playback"))
        case "goto":
            try engine.goto(try arg(parts, 1, "playback"), cue: Int(try arg(parts, 2, "cue number")) ?? 0)
        case "release":
            try engine.release(try arg(parts, 1, "playback"))
        case "fader":
            try engine.setFader(try arg(parts, 1, "playback"), Double(try arg(parts, 2, "level")) ?? 0)
        case "flash":
            try engine.flash(try arg(parts, 1, "playback"), down: truth(try arg(parts, 2, "on/off")))
        case "temp":
            try engine.temp(try arg(parts, 1, "playback"), down: truth(try arg(parts, 2, "on/off")))
        case "toggle":
            try engine.toggle(try arg(parts, 1, "playback"))
        case "press":
            try engine.press(try arg(parts, 1, "playback"), down: parts.count < 3 ? true : truth(parts[2]))
        case "blackout":
            engine.setBlackout(parts.count < 2 ? true : truth(parts[1]))
        case "master":
            engine.setGrandMaster(Double(try arg(parts, 1, "level")) ?? 1)
        case "page":
            try engine.setPage(Int(try arg(parts, 1, "page")) ?? 0)
        case "cue":
            try engine.goCue(named: parts.dropFirst().joined(separator: " "))
        case "programmer":
            if parts.count >= 2 && parts[1] == "clear" {
                engine.clearProgrammer()
            } else if parts.count >= 2 && parts[1] == "enable" {
                engine.setProgrammerEnabled(true)
            } else if parts.count >= 2 && parts[1] == "disable" {
                engine.setProgrammerEnabled(false)
            } else {
                try engine.setProgrammer(
                    fixture: try arg(parts, 1, "fixture"),
                    attribute: try arg(parts, 2, "attribute"),
                    value: Double(try arg(parts, 3, "value")) ?? 0
                )
                engine.setProgrammerEnabled(true)
            }
        case "park":
            try engine.park(
                fixture: try arg(parts, 1, "fixture"),
                attribute: try arg(parts, 2, "attribute"),
                value: Double(try arg(parts, 3, "value"))
            )
        case "unpark":
            try engine.park(fixture: try arg(parts, 1, "fixture"), attribute: try arg(parts, 2, "attribute"), value: nil)
        case "show", "status":
            print(engine.stageReport())
            return true
        case "help":
            print(commandHelp)
            return true
        default:
            fputs("Unknown command \(verb). Type help.\n", stderr)
            return true
        }
        fputs(engine.stageReport() + "\n", stderr)
    } catch {
        fputs("\(error)\n", stderr)
    }
    return true
}

private func makeOutput(_ name: String, _ invocation: Invocation, _ show: Show) throws -> DMXOutput {
    switch name {
    case "loopback", "mock":
        return LoopbackOutput()
    case "artnet", "art-net":
        guard let ip = invocation.options["ip"] else {
            throw LightError("Art-Net needs --ip <node address>")
        }
        let port = UInt16(invocation.options["port"] ?? "") ?? ArtNet.port
        return try ArtNetOutput(host: ip, port: port, universeOffset: show.settings.artNetUniverseOffset)
    case "sacn", "e131", "e1.31":
        let priority = UInt8(invocation.options["sacn-priority"] ?? "") ?? UInt8(min(show.settings.sacnPriority, 200))
        if invocation.flags.contains("multicast") {
            return try SACNOutput(
                multicast: true,
                priority: priority,
                sourceName: show.settings.sacnSourceName
            )
        }
        guard let ip = invocation.options["ip"] else {
            throw LightError("sACN unicast needs --ip, or pass --multicast")
        }
        return try SACNOutput(
            host: ip,
            multicast: false,
            priority: priority,
            sourceName: show.settings.sacnSourceName
        )
    default:
        throw LightError("Unknown protocol \(name). Use artnet, sacn, or loopback.")
    }
}

private func loadShow(_ invocation: Invocation) throws -> Show {
    guard let path = invocation.positionals.first else {
        throw LightError("Give a show file. Example: lightctl run Samples/sample-show.json --protocol artnet --ip 10.0.0.50")
    }
    return try Show.load(from: URL(fileURLWithPath: path))
}

private func parse(_ arguments: ArraySlice<String>) -> Invocation {
    var invocation = Invocation()
    var tokens = Array(arguments)
    func takeValue(_ index: inout Int) -> String? {
        let next = index + 1
        guard next < tokens.count, !tokens[next].hasPrefix("-") else { return nil }
        index = next
        return tokens[next]
    }
    var index = 0
    while index < tokens.count {
        let token = tokens[index]
        if token.hasPrefix("--") {
            let key = String(token.dropFirst(2))
            if let value = takeValue(&index) {
                invocation.options[key] = value
            } else {
                invocation.flags.insert(key)
            }
        } else if invocation.command.isEmpty {
            invocation.command = token
        } else {
            invocation.positionals.append(token)
        }
        index += 1
    }
    return invocation
}

private func readLine(timeout: Double, buffer: inout Data, open: inout Bool) -> String? {
    if let existing = takeLine(&buffer) { return existing }
    var pollItem = pollfd(fd: STDIN_FILENO, events: Int16(POLLIN), revents: 0)
    let waited = poll(&pollItem, 1, Int32(max(1, timeout * 1000)))
    if waited <= 0 { return nil }
    if pollItem.revents & Int16(POLLIN) == 0 {
        if pollItem.revents & Int16(POLLHUP) != 0 { open = false }
        return nil
    }
    var chunk = [UInt8](repeating: 0, count: 1024)
    let count = read(STDIN_FILENO, &chunk, chunk.count)
    if count <= 0 {
        open = false
        return takeLine(&buffer)
    }
    buffer.append(contentsOf: chunk.prefix(count))
    return takeLine(&buffer)
}

private func takeLine(_ buffer: inout Data) -> String? {
    guard let newline = buffer.firstIndex(of: 10) else { return nil }
    let line = buffer.prefix(upTo: newline)
    buffer.removeSubrange(...newline)
    return String(data: Data(line), encoding: .utf8)?
        .trimmingCharacters(in: .whitespacesAndNewlines)
}

private func arg(_ parts: [String], _ index: Int, _ name: String) throws -> String {
    guard index < parts.count else { throw LightError("Missing \(name)") }
    return parts[index]
}

private func truth(_ text: String) -> Bool {
    !["0", "off", "false", "up", "release"].contains(text.lowercased())
}

private let helpHint = "Commands: go, back, goto, release, fader, flash, temp, toggle, blackout, master, cue, quit."

private let commandHelp = """
go <playback>
back <playback>
goto <playback> <cue number>
release <playback>
fader <playback> <0-1>
flash <playback> on|off
temp <playback> on|off
toggle <playback>
press <playback> on|off
blackout on|off
master <0-1>
page <id>
cue <name>
programmer <fixture> <attribute> <value>
programmer clear
park <fixture> <attribute> <value>
unpark <fixture> <attribute>
show
quit
"""

private let helpText = """
lightctl — drive a LightEngine show

  lightctl dump <show.json>
  lightctl run <show.json> --protocol artnet --ip 10.0.0.50
  lightctl run <show.json> --protocol sacn --ip 10.0.0.50
  lightctl run <show.json> --protocol sacn --multicast
  lightctl run <show.json> --protocol loopback --seconds 2
  lightctl discover --seconds 3
  lightctl import-ofl fixture.json
  lightctl import-lightkey fixture.tsv
  lightctl import-lightkey project.lightkeyproj show.json
  lightctl mcp <show.json>
  lightctl mcp <show.json> --read-only
  lightctl mcp <show.json> --http 53721

mcp speaks Model Context Protocol on stdio (one JSON-RPC message per line).
--http also serves Streamable HTTP at http://127.0.0.1:<port>/mcp.
--read-only refuses tools that change the show.

run options:
  --fps <hz>            default 44
  --seconds <n>         exit after n seconds
  --commands "go overlay; sleep 2; release overlay"
  --port <n>            Art-Net port, default 6454
  --sacn-priority <0-200>
  --multicast           sACN multicast instead of unicast
  --control-port <n>    local control API port, default 8721
  --no-control          do not listen for Companion or Stream Deck

The control API binds to 127.0.0.1. WebSocket state is /api/v1/events. OSC still uses the show oscPort.

While running, type commands on stdin. Pages only change the view; playbacks keep outputting.
"""
