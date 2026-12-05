import XCTest
import Foundation
@testable import LightEngine
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// Spawns `lightctl mcp` and speaks the real stdio handshake.
final class MCPStdioServerTests: XCTestCase {
    func testHandshakeListAndCall() throws {
        let binary = try XCTUnwrap(Self.lightctl(), "lightctl was not built next to the tests")
        let show = try Self.writeShow()
        let proc = try MCPChild(binary: binary, arguments: ["mcp", show, "--protocol", "loopback"])
        defer { proc.stop() }

        try proc.send(#"{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{}}}"#)
        let initReply = MCPRig.object(try proc.readLine(timeout: 8))
        let result = initReply["result"] as? [String: Any] ?? [:]
        XCTAssertEqual(result["protocolVersion"] as? String, "2025-03-26")
        XCTAssertEqual((result["serverInfo"] as? [String: Any])?["name"] as? String, "lighting")
        XCTAssertNotNil((result["capabilities"] as? [String: Any])?["tools"])
        XCTAssertFalse((result["instructions"] as? String ?? "").isEmpty)

        try proc.send(#"{"jsonrpc":"2.0","method":"notifications/initialized"}"#)
        try proc.send(#"{"jsonrpc":"2.0","id":2,"method":"ping"}"#)
        XCTAssertEqual(try proc.readLine(timeout: 5), #"{"jsonrpc":"2.0","id":2,"result":{}}"#)

        try proc.send(#"{"jsonrpc":"2.0","id":3,"method":"tools/list"}"#)
        let list = MCPRig.object(try proc.readLine(timeout: 5))
        let tools = (list["result"] as? [String: Any])?["tools"] as? [[String: Any]] ?? []
        let names = Set(tools.compactMap { $0["name"] as? String })
        XCTAssertTrue(names.isSuperset(of: [
            "set_intensity", "set_color", "set_gobo", "set_position", "set_haze",
            "set_energy", "build_song_cues", "cue_from_slide", "recall_preset",
            "list_presets", "get_stage", "list_rig",
        ]))
        let color = tools.first { $0["name"] as? String == "set_color" }
        XCTAssertEqual((color?["annotations"] as? [String: Any])?["readOnlyHint"] as? Bool, false)

        let colorCall = try Self.call(proc, id: 4, name: "set_color", arguments: ["targets": ["washes"], "hex": "#ff0000"])
        XCTAssertEqual(colorCall.isError, false)
        XCTAssertTrue(colorCall.text.contains("w1"), colorCall.text)

        let position = try Self.call(proc, id: 5, name: "set_position", arguments: ["targets": ["movers"], "pan": 0.4, "tilt": 0.6])
        XCTAssertEqual(position.isError, false, position.text)
        XCTAssertTrue(position.text.contains("m1"), position.text)

        let gobo = try Self.call(proc, id: 6, name: "set_gobo", arguments: ["targets": ["movers"], "slot": 0.2])
        XCTAssertEqual(gobo.isError, false, gobo.text)

        let haze = try Self.call(proc, id: 7, name: "set_haze", arguments: ["percent": 10])
        XCTAssertEqual(haze.isError, false, haze.text)
        XCTAssertTrue(haze.text.contains("hz"), haze.text)

        let energy = try Self.call(proc, id: 8, name: "set_energy", arguments: ["energy": 8, "targets": ["washes"]])
        XCTAssertEqual(energy.isError, false, energy.text)
        XCTAssertTrue(energy.text.contains("8/10"), energy.text)

        let cues = try Self.call(proc, id: 9, name: "build_song_cues", arguments: [
            "song": "Grace",
            "sections": ["Intro", "Verse", "Chorus", "Bridge"],
        ])
        XCTAssertEqual(cues.isError, false, cues.text)
        XCTAssertTrue(cues.text.contains("Grace - Intro"), cues.text)
        XCTAssertTrue(cues.text.contains("Grace - Verse"), cues.text)
        XCTAssertTrue(cues.text.contains("Grace - Chorus"), cues.text)
        XCTAssertTrue(cues.text.contains("Grace - Bridge"), cues.text)

        let presets = try Self.call(proc, id: 10, name: "list_presets", arguments: [:])
        XCTAssertEqual(presets.text, "No presets")
        XCTAssertEqual(presets.isError, false)

        try proc.send(#"{"jsonrpc":"2.0","id":11,"method":"tools/call","params":{"name":"nope"}}"#)
        let unknown = MCPRig.object(try proc.readLine(timeout: 5))
        XCTAssertEqual((unknown["error"] as? [String: Any])?["code"] as? Int, -32602)

        try proc.send("not json")
        let garbage = MCPRig.object(try proc.readLine(timeout: 5))
        XCTAssertEqual((garbage["error"] as? [String: Any])?["code"] as? Int, -32700)
    }

    func testReadOnlyRejectsAChange() throws {
        let binary = try XCTUnwrap(Self.lightctl(), "lightctl was not built next to the tests")
        let show = try Self.writeShow()
        let proc = try MCPChild(binary: binary, arguments: ["mcp", show, "--read-only"])
        defer { proc.stop() }
        try proc.send(#"{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18"}}"#)
        _ = try proc.readLine(timeout: 8)
        try proc.send(##"{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"set_color","arguments":{"targets":["w1"],"hex":"#fff"}}}"##)
        let locked = MCPRig.object(try proc.readLine(timeout: 5))
        let message = (locked["error"] as? [String: Any])?["message"] as? String ?? ""
        XCTAssertEqual((locked["error"] as? [String: Any])?["code"] as? Int, -32602)
        XCTAssertTrue(message.contains("set_color"), message)
        let rig = try Self.call(proc, id: 3, name: "list_rig", arguments: [:])
        XCTAssertEqual(rig.isError, false, rig.text)
        XCTAssertTrue(rig.text.contains("w1"), rig.text)
    }

    private struct ToolReply {
        var text: String
        var isError: Bool
    }

    private static func call(_ proc: MCPChild, id: Int, name: String, arguments: [String: Any]) throws -> ToolReply {
        var params: [String: Any] = ["name": name]
        if !arguments.isEmpty { params["arguments"] = arguments }
        let body: [String: Any] = ["jsonrpc": "2.0", "id": id, "method": "tools/call", "params": params]
        let data = try JSONSerialization.data(withJSONObject: body, options: [.sortedKeys])
        try proc.send(String(data: data, encoding: .utf8) ?? "")
        let object = MCPRig.object(try proc.readLine(timeout: 5))
        let result = object["result"] as? [String: Any] ?? [:]
        let text = ((result["content"] as? [[String: Any]])?.first)?["text"] as? String ?? ""
        return ToolReply(text: text, isError: result["isError"] as? Bool ?? true)
    }

    private static func writeShow() throws -> String {
        let dir = NSTemporaryDirectory() + "mcp-stdio-" + UUID().uuidString
        try FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        let path = dir + "/show.json"
        try JSONEncoder().encode(MCPRig.show()).write(to: URL(fileURLWithPath: path))
        return path
    }

    private static func lightctl() -> URL? {
        var urls: [URL] = []
        if let env = ProcessInfo.processInfo.environment["LIGHTCTL"] {
            urls.append(URL(fileURLWithPath: env))
        }
        var cursor = Bundle.main.bundleURL
        let cwd = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        for _ in 0..<8 {
            urls.append(cursor.appendingPathComponent("lightctl"))
            urls.append(cursor.appendingPathComponent(".build/debug/lightctl"))
            cursor.deleteLastPathComponent()
        }
        urls.append(cwd.appendingPathComponent(".build/debug/lightctl"))
        return urls.first { FileManager.default.isExecutableFile(atPath: $0.path) }
    }
}

private struct MCPChildError: Error, CustomStringConvertible {
    var message: String
    var description: String { message }
}

private final class MCPChild {
    let process = Process()
    private let input = Pipe()
    private let output = Pipe()
    private let errors = Pipe()
    private var buffer = Data()
    private let fd: Int32

    init(binary: URL, arguments: [String]) throws {
        process.executableURL = binary
        process.arguments = arguments
        process.standardInput = input
        process.standardOutput = output
        process.standardError = errors
        fd = output.fileHandleForReading.fileDescriptor
        let flags = fcntl(fd, F_GETFL, 0)
        if flags >= 0 { _ = fcntl(fd, F_SETFL, flags | O_NONBLOCK) }
        let errFlags = fcntl(errors.fileHandleForReading.fileDescriptor, F_GETFL, 0)
        if errFlags >= 0 { _ = fcntl(errors.fileHandleForReading.fileDescriptor, F_SETFL, errFlags | O_NONBLOCK) }
        try process.run()
    }

    func send(_ line: String) throws {
        guard let data = (line + "\n").data(using: .utf8) else { return }
        try input.fileHandleForWriting.write(contentsOf: data)
    }

    func readLine(timeout: TimeInterval) throws -> String {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if let newline = buffer.firstIndex(of: 10) {
                let line = buffer.prefix(upTo: newline)
                buffer.removeSubrange(...newline)
                return String(data: Data(line), encoding: .utf8)?
                    .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            }
            var item = pollfd(fd: fd, events: Int16(POLLIN), revents: 0)
            let remaining = Int32(max(1, deadline.timeIntervalSinceNow * 1000))
            let waited = poll(&item, 1, remaining)
            if waited > 0 {
                var chunk = [UInt8](repeating: 0, count: 8192)
                let count = read(fd, &chunk, chunk.count)
                if count > 0 {
                    buffer.append(contentsOf: chunk.prefix(count))
                } else if count == 0 {
                    break
                }
            } else if waited < 0 && errno != EINTR {
                break
            }
        }
        throw MCPChildError(message: "timed out waiting for MCP stdout. stderr: \(stderrText())")
    }

    func stop() {
        try? input.fileHandleForWriting.close()
        let deadline = Date().addingTimeInterval(2)
        while process.isRunning, Date() < deadline {
            Thread.sleep(forTimeInterval: 0.05)
        }
        if process.isRunning {
            process.terminate()
            process.waitUntilExit()
        }
    }

    private func stderrText() -> String {
        let err = errors.fileHandleForReading.fileDescriptor
        var chunk = [UInt8](repeating: 0, count: 4096)
        let count = read(err, &chunk, chunk.count)
        guard count > 0 else { return "" }
        return String(data: Data(chunk.prefix(count)), encoding: .utf8) ?? ""
    }
}
