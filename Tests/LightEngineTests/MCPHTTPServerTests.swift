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

private struct MCPHTTPTestError: Error, CustomStringConvertible {
    var message: String
    var description: String { message }
}

/// Streamable HTTP against a live engine: initialize, tools/list, tools/call, and the error statuses.
final class MCPHTTPServerTests: XCTestCase {
    func testHandshakeListAndCall() throws {
        let engine = try MCPRig.engine()
        let http = try MCPHTTPServer.start(server: MCPToolRegistry.server(engine: engine), port: 0)
        defer { http.stop() }

        let (status, body, headers) = try exchange(http, method: "POST", body: #"{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{}}}"#, accept: "application/json, text/event-stream")
        XCTAssertEqual(status, 200)
        let session = headers["mcp-session-id"] ?? ""
        XCTAssertFalse(session.isEmpty)
        let opened = MCPRig.object(body)
        XCTAssertEqual((opened["result"] as? [String: Any])?["protocolVersion"] as? String, "2025-06-18")
        XCTAssertEqual(((opened["result"] as? [String: Any])?["serverInfo"] as? [String: Any])?["name"] as? String, "lighting")

        let (noted, _, _) = try exchange(http, method: "POST", body: #"{"jsonrpc":"2.0","method":"notifications/initialized"}"#, session: session, accept: "application/json, text/event-stream")
        XCTAssertEqual(noted, 202)

        let (listStatus, listBody, _) = try exchange(
            http,
            method: "POST",
            body: #"{"jsonrpc":"2.0","id":2,"method":"tools/list"}"#,
            session: session,
            protocolVersion: "2025-06-18",
            accept: "application/json, text/event-stream"
        )
        XCTAssertEqual(listStatus, 200)
        let tools = ((MCPRig.object(listBody)["result"] as? [String: Any])?["tools"] as? [[String: Any]]) ?? []
        XCTAssertTrue(tools.contains { $0["name"] as? String == "set_intensity" })
        XCTAssertTrue(tools.contains { $0["name"] as? String == "recall_preset" })
        let reader = tools.first { $0["name"] as? String == "list_presets" }
        XCTAssertEqual((reader?["annotations"] as? [String: Any])?["readOnlyHint"] as? Bool, true)

        let call = #"{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"set_intensity","arguments":{"targets":["w1"],"level":1}}}"#
        let (callStatus, callBody, _) = try exchange(http, method: "POST", body: call, session: session, protocolVersion: "2025-06-18", accept: "application/json, text/event-stream")
        XCTAssertEqual(callStatus, 200)
        let callResult = (MCPRig.object(callBody)["result"] as? [String: Any]) ?? [:]
        XCTAssertEqual(callResult["isError"] as? Bool, false)
        XCTAssertTrue((((callResult["content"] as? [[String: Any]])?.first)?["text"] as? String ?? "").contains("w1"))
        XCTAssertEqual(MCPRig.level(engine, "w1", "dimmer"), 1)

        let (missing, _, _) = try exchange(http, method: "POST", body: #"{"jsonrpc":"2.0","id":4,"method":"tools/list"}"#, accept: "application/json, text/event-stream")
        XCTAssertEqual(missing, 400)
        let (unknown, _, _) = try exchange(http, method: "POST", body: #"{"jsonrpc":"2.0","id":5,"method":"tools/list"}"#, session: "no-such-session", accept: "application/json, text/event-stream")
        XCTAssertEqual(unknown, 404)
        let (bad, badBody, _) = try exchange(http, method: "POST", body: "not json", session: session, accept: "application/json, text/event-stream")
        XCTAssertEqual(bad, 400)
        XCTAssertEqual((MCPRig.object(badBody)["error"] as? [String: Any])?["code"] as? Int, -32700)
        let (denied, _, _) = try exchange(http, method: "POST", body: #"{"jsonrpc":"2.0","id":6,"method":"ping"}"#, session: session, accept: "application/json, text/event-stream", origin: "https://evil.example")
        XCTAssertEqual(denied, 403)

        let (gone, _, _) = try exchange(http, method: "DELETE", session: session)
        XCTAssertEqual(gone, 204)
        let (after, _, _) = try exchange(http, method: "POST", body: #"{"jsonrpc":"2.0","id":7,"method":"tools/list"}"#, session: session, accept: "application/json, text/event-stream")
        XCTAssertEqual(after, 404)
    }

    func testGetOpensAnEventStream() throws {
        let engine = try MCPRig.engine()
        let http = try MCPHTTPServer.start(server: MCPToolRegistry.server(engine: engine), port: 0)
        defer { http.stop() }
        let (status, body, headers) = try exchange(http, method: "POST", body: #"{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05"}}"#, accept: "application/json, text/event-stream")
        XCTAssertEqual(status, 200, body)
        let session = try XCTUnwrap(headers["mcp-session-id"])
        let stream = try eventStreamHeader(http, session: session)
        XCTAssertEqual(stream.status, 200)
        XCTAssertTrue(stream.contentType.contains("text/event-stream"), stream.contentType)
    }

    private func exchange(
        _ http: MCPHTTPServer,
        method: String,
        body: String = "",
        session: String? = nil,
        protocolVersion: String? = nil,
        accept: String? = nil,
        origin: String? = nil
    ) throws -> (Int, String, [String: String]) {
        let raw = try rawRequest(http, method: method, body: body, session: session, protocolVersion: protocolVersion, accept: accept, origin: origin)
        return (raw.status, raw.body, raw.headers)
    }

    private func eventStreamHeader(_ http: MCPHTTPServer, session: String) throws -> (status: Int, contentType: String) {
        let reply = try rawRequest(http, method: "GET", session: session, accept: "text/event-stream", stopAtHeaders: true)
        return (reply.status, reply.headers["content-type"] ?? "")
    }

    private struct RawReply {
        var status: Int
        var headers: [String: String]
        var body: String
    }

    /// A tiny HTTP/1.1 client so tests can set Origin and stop after SSE headers.
    private func rawRequest(
        _ http: MCPHTTPServer,
        method: String,
        body: String = "",
        session: String? = nil,
        protocolVersion: String? = nil,
        accept: String? = nil,
        origin: String? = nil,
        stopAtHeaders: Bool = false
    ) throws -> RawReply {
        #if canImport(Darwin)
        let fd = socket(AF_INET, SOCK_STREAM, 0)
        #else
        let fd = socket(AF_INET, Int32(SOCK_STREAM.rawValue), 0)
        #endif
        if fd < 0 { throw MCPHTTPTestError(message: "socket failed") }
        defer { _ = close(fd) }
        var address = sockaddr_in()
        address.sin_family = sa_family_t(AF_INET)
        address.sin_port = UInt16(http.port).bigEndian
        guard "127.0.0.1".withCString({ inet_pton(AF_INET, $0, &address.sin_addr) }) == 1 else {
            throw MCPHTTPTestError(message: "inet_pton failed")
        }
        let connected = withUnsafePointer(to: &address) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { rebound in
                connect(fd, rebound, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        if connected != 0 { throw MCPHTTPTestError(message: "connect failed") }
        var head = "\(method) /mcp HTTP/1.1\r\nHost: 127.0.0.1:\(http.port)\r\nConnection: close\r\n"
        if let accept { head += "Accept: \(accept)\r\n" }
        if let session { head += "Mcp-Session-Id: \(session)\r\n" }
        if let protocolVersion { head += "MCP-Protocol-Version: \(protocolVersion)\r\n" }
        if let origin { head += "Origin: \(origin)\r\n" }
        if method == "POST" {
            head += "Content-Type: application/json\r\nContent-Length: \(body.utf8.count)\r\n"
        }
        head += "\r\n"
        var payload = Data(head.utf8)
        if method == "POST" { payload.append(Data(body.utf8)) }
        var sent = 0
        let bytes = [UInt8](payload)
        while sent < bytes.count {
            let count = bytes[sent...].withUnsafeBytes { raw -> Int in
                guard let base = raw.baseAddress else { return -1 }
                return send(fd, base, raw.count, 0)
            }
            if count <= 0 { throw MCPHTTPTestError(message: "send failed") }
            sent += count
        }
        var data = Data()
        let deadline = Date().addingTimeInterval(5)
        while Date() < deadline {
            if stopAtHeaders, data.range(of: Data([13, 10, 13, 10])) != nil { break }
            var item = pollfd(fd: fd, events: Int16(POLLIN), revents: 0)
            let waited = poll(&item, 1, 200)
            if waited == 0 { continue }
            if waited < 0 { break }
            var chunk = [UInt8](repeating: 0, count: 4096)
            let count = recv(fd, &chunk, chunk.count, 0)
            if count <= 0 { break }
            data.append(contentsOf: chunk.prefix(count))
            if !stopAtHeaders, let headerEnd = data.range(of: Data([13, 10, 13, 10])) {
                let headerText = String(data: data.subdata(in: 0..<headerEnd.lowerBound), encoding: .utf8) ?? ""
                let length = contentLength(headerText)
                if data.count >= headerEnd.upperBound + length { break }
            }
        }
        guard let headerEnd = data.range(of: Data([13, 10, 13, 10])),
              let headerText = String(data: data.subdata(in: 0..<headerEnd.lowerBound), encoding: .utf8) else {
            throw MCPHTTPTestError(message: "no HTTP response")
        }
        let statusLine = headerText.split(separator: "\r\n").first ?? ""
        let status = Int(statusLine.split(separator: " ").dropFirst().first ?? "") ?? 0
        var headers: [String: String] = [:]
        for line in headerText.split(separator: "\r\n").dropFirst() {
            guard let colon = line.firstIndex(of: ":") else { continue }
            let key = line[..<colon].trimmingCharacters(in: .whitespaces).lowercased()
            let value = line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces)
            headers[String(key)] = String(value)
        }
        let bodyText = String(data: data.subdata(in: headerEnd.upperBound..<data.count), encoding: .utf8) ?? ""
        return RawReply(status: status, headers: headers, body: bodyText)
    }

    private func contentLength(_ header: String) -> Int {
        for line in header.split(separator: "\r\n") {
            let lower = line.lowercased()
            if lower.hasPrefix("content-length:") {
                return Int(line.split(separator: ":").dropFirst().joined().trimmingCharacters(in: .whitespaces)) ?? 0
            }
        }
        return 0
    }
}
