import Foundation
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// Streamable HTTP MCP endpoint on localhost. One path, `POST` for JSON-RPC,
/// `GET` for the server-sent event stream, `DELETE` to end a session.
/// Binds to 127.0.0.1 only.
public final class MCPHTTPServer {
    public static let defaultPort = 53721
    public static let path = "/mcp"

    public let port: Int
    public var url: String { "http://127.0.0.1:\(port)\(Self.path)" }

    private let run: Run

    private init(port: Int, run: Run) {
        self.port = port
        self.run = run
    }

    /// `port` 0 asks the kernel for a free port. The bound port is `port`.
    public static func start(server: MCPServer, host: String = "127.0.0.1", port: Int = 0) throws -> MCPHTTPServer {
        guard host == "127.0.0.1" || host == "localhost" else {
            throw LightError("MCP HTTP listens on localhost only")
        }
        guard (0...65535).contains(port) else {
            throw LightError("MCP HTTP port is out of range")
        }
        let fd = try listenSocket(port: port)
        let bound = try boundPort(fd)
        let run = Run(server: server, listenFD: fd)
        let http = MCPHTTPServer(port: bound, run: run)
        run.start()
        return http
    }

    public func stop() {
        run.stop()
    }

    deinit { stop() }

    private static func listenSocket(port: Int) throws -> Int32 {
        #if canImport(Darwin)
        let fd = socket(AF_INET, SOCK_STREAM, 0)
        #else
        let fd = socket(AF_INET, Int32(SOCK_STREAM.rawValue), 0)
        #endif
        if fd < 0 { throw LightError("Could not open MCP socket: \(lastError())") }
        var reuse: Int32 = 1
        _ = setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &reuse, socklen_t(MemoryLayout<Int32>.size))
        #if canImport(Darwin)
        var noSignal: Int32 = 1
        _ = setsockopt(fd, SOL_SOCKET, SO_NOSIGPIPE, &noSignal, socklen_t(MemoryLayout<Int32>.size))
        #endif
        var address = sockaddr_in()
        address.sin_family = sa_family_t(AF_INET)
        address.sin_port = UInt16(port).bigEndian
        guard "127.0.0.1".withCString({ inet_pton(AF_INET, $0, &address.sin_addr) }) == 1 else {
            _ = close(fd)
            throw LightError("Could not parse 127.0.0.1")
        }
        let bound = withUnsafePointer(to: &address) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { rebound in
                bind(fd, rebound, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        if bound != 0 {
            let message = lastError()
            _ = close(fd)
            throw LightError("Could not bind MCP HTTP port \(port): \(message)")
        }
        if listen(fd, 16) != 0 {
            let message = lastError()
            _ = close(fd)
            throw LightError("Could not listen for MCP HTTP: \(message)")
        }
        return fd
    }

    private static func boundPort(_ fd: Int32) throws -> Int {
        var address = sockaddr_in()
        var length = socklen_t(MemoryLayout<sockaddr_in>.size)
        let result = withUnsafeMutablePointer(to: &address) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { rebound in
                getsockname(fd, rebound, &length)
            }
        }
        if result != 0 { throw LightError("Could not read MCP HTTP port: \(lastError())") }
        return Int(UInt16(bigEndian: address.sin_port))
    }

    private static func lastError() -> String {
        String(cString: strerror(errno))
    }
}

private final class Run {
    struct Session {
        var protocolVersion: String
    }

    let server: MCPServer
    private var listenFD: Int32
    private var running = true
    private var sessions: [String: Session] = [:]
    private let lock = NSLock()
    private let group = DispatchGroup()

    init(server: MCPServer, listenFD: Int32) {
        self.server = server
        self.listenFD = listenFD
    }

    func start() {
        group.enter()
        Thread.detachNewThread { [weak self] in
            defer { self?.group.leave() }
            self?.acceptLoop()
        }
    }

    func stop() {
        lock.lock()
        let fd = listenFD
        let already = !running
        running = false
        listenFD = -1
        lock.unlock()
        if fd >= 0 {
            _ = shutdown(fd, Int32(SHUT_RDWR))
            _ = close(fd)
        }
        if !already {
            _ = group.wait(timeout: .now() + 2)
        }
    }

    private var isRunning: Bool {
        lock.lock()
        defer { lock.unlock() }
        return running
    }

    private func acceptLoop() {
        while isRunning {
            var item = pollfd(fd: listenFD, events: Int16(POLLIN), revents: 0)
            let waited = poll(&item, 1, 200)
            if waited < 0 {
                if errno == EINTR { continue }
                break
            }
            if waited == 0 { continue }
            var storage = sockaddr_in()
            var length = socklen_t(MemoryLayout<sockaddr_in>.size)
            let client = withUnsafeMutablePointer(to: &storage) { pointer in
                pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { rebound in
                    accept(self.listenFD, rebound, &length)
                }
            }
            if client < 0 { continue }
            #if canImport(Darwin)
            var noSignal: Int32 = 1
            _ = setsockopt(client, SOL_SOCKET, SO_NOSIGPIPE, &noSignal, socklen_t(MemoryLayout<Int32>.size))
            #endif
            group.enter()
            Thread.detachNewThread { [weak self] in
                defer { self?.group.leave() }
                self?.serve(client)
            }
        }
    }

    private func serve(_ fd: Int32) {
        defer { _ = close(fd) }
        guard let request = readRequest(fd) else { return }
        let method = request.method
        let headers = request.headers
        if !hostAllowed(headers["host"]) {
            writeJSON(fd, status: 403, reason: "Forbidden", body: rpcError(nil, -32000, "Host is not local"), session: nil, version: nil)
            return
        }
        if let origin = headers["origin"], !originAllowed(origin) {
            writeJSON(fd, status: 403, reason: "Forbidden", body: rpcError(nil, -32000, "Origin is not allowed"), session: nil, version: nil)
            return
        }
        if method == "OPTIONS" {
            writeRaw(fd, status: 204, reason: "No Content", extra: cors(headers), body: Data())
            return
        }
        guard request.path == MCPHTTPServer.path else {
            writeJSON(fd, status: 404, reason: "Not Found", body: rpcError(nil, -32000, "Not found"), session: nil, version: nil)
            return
        }
        switch method {
        case "POST":
            post(fd, request)
        case "GET":
            get(fd, request)
        case "DELETE":
            delete(fd, request)
        default:
            var extra = cors(headers)
            extra["Allow"] = "GET, POST, DELETE, OPTIONS"
            writeRaw(fd, status: 405, reason: "Method Not Allowed", extra: extra, body: Data())
        }
    }

    private func post(_ fd: Int32, _ request: Request) {
        if let accept = request.headers["accept"], !accept.contains("*/*"),
           !accept.contains("application/json"), !accept.contains("text/event-stream") {
            writeRaw(fd, status: 406, reason: "Not Acceptable", extra: cors(request.headers), body: Data("Accept must include application/json or text/event-stream".utf8))
            return
        }
        let parsed = JSONRPCMessage.parse(request.body)
        if case .error(let id, let code, let message) = parsed, code == -32700 || code == -32600 {
            let text = String(data: request.body, encoding: .utf8) ?? ""
            let payload = server.handle(text) ?? JSONRPCMessage.error(id: id, code: code, message: message)
            writeJSON(fd, status: 400, reason: "Bad Request", body: payload, session: nil, version: nil, headers: request.headers)
            return
        }
        let method = requestMethod(request.body)
        let sessionID = request.headers["mcp-session-id"]
        if method != "initialize" {
            guard let sessionID, !sessionID.isEmpty else {
                writeJSON(fd, status: 400, reason: "Bad Request", body: rpcError(nil, -32000, "Missing Mcp-Session-Id"), session: nil, version: nil, headers: request.headers)
                return
            }
            guard session(sessionID) != nil else {
                writeJSON(fd, status: 404, reason: "Not Found", body: rpcError(nil, -32000, "Session not found"), session: nil, version: nil, headers: request.headers)
                return
            }
            if let offered = request.headers["mcp-protocol-version"], !MCPServer.supportedProtocolVersions.contains(offered) {
                writeJSON(fd, status: 400, reason: "Bad Request", body: rpcError(nil, -32600, "Unsupported MCP-Protocol-Version"), session: sessionID, version: nil, headers: request.headers)
                return
            }
        }
        let text = String(data: request.body, encoding: .utf8) ?? ""
        guard let reply = server.handle(text) else {
            writeRaw(fd, status: 202, reason: "Accepted", extra: cors(request.headers), body: Data())
            return
        }
        var minted: String?
        var version = MCPServer.latestProtocolVersion
        if method == "initialize" {
            version = MCPServer.negotiate(protocolVersion(request.body))
            minted = UUID().uuidString.lowercased()
            remember(minted!, version: version)
        } else if let sessionID, let known = session(sessionID) {
            version = known.protocolVersion
            minted = sessionID
        }
        writeJSON(fd, status: 200, reason: "OK", body: reply, session: minted, version: version, headers: request.headers)
    }

    private func get(_ fd: Int32, _ request: Request) {
        if let accept = request.headers["accept"], !accept.contains("*/*"), !accept.contains("text/event-stream") {
            writeRaw(fd, status: 406, reason: "Not Acceptable", extra: cors(request.headers), body: Data("Accept must include text/event-stream".utf8))
            return
        }
        guard let sessionID = request.headers["mcp-session-id"], let known = session(sessionID) else {
            let missing = request.headers["mcp-session-id"] == nil
            writeJSON(
                fd,
                status: missing ? 400 : 404,
                reason: missing ? "Bad Request" : "Not Found",
                body: rpcError(nil, -32000, missing ? "Missing Mcp-Session-Id" : "Session not found"),
                session: nil,
                version: nil,
                headers: request.headers
            )
            return
        }
        var head = "HTTP/1.1 200 OK\r\n"
        head += "Content-Type: text/event-stream\r\n"
        head += "Cache-Control: no-cache\r\n"
        head += "Connection: keep-alive\r\n"
        head += "Mcp-Session-Id: \(sessionID)\r\n"
        head += "MCP-Protocol-Version: \(known.protocolVersion)\r\n"
        for (key, value) in cors(request.headers) { head += "\(key): \(value)\r\n" }
        head += "\r\n"
        guard sendAll(fd, Data(head.utf8)), sendAll(fd, Data(": lighting mcp\n\n".utf8)) else { return }
        var ticks = 0
        while isRunning {
            var item = pollfd(fd: fd, events: Int16(POLLIN), revents: 0)
            let waited = poll(&item, 1, 1000)
            if waited > 0 {
                var scratch = [UInt8](repeating: 0, count: 32)
                let count = recv(fd, &scratch, scratch.count, 0)
                if count <= 0 { break }
            } else if waited < 0 && errno != EINTR {
                break
            }
            ticks += 1
            if ticks >= 15 {
                ticks = 0
                if !sendAll(fd, Data(": ping\n\n".utf8)) { break }
            }
        }
    }

    private func delete(_ fd: Int32, _ request: Request) {
        guard let sessionID = request.headers["mcp-session-id"] else {
            writeJSON(fd, status: 400, reason: "Bad Request", body: rpcError(nil, -32000, "Missing Mcp-Session-Id"), session: nil, version: nil, headers: request.headers)
            return
        }
        guard forget(sessionID) else {
            writeJSON(fd, status: 404, reason: "Not Found", body: rpcError(nil, -32000, "Session not found"), session: nil, version: nil, headers: request.headers)
            return
        }
        writeRaw(fd, status: 204, reason: "No Content", extra: cors(request.headers), body: Data())
    }

    private func remember(_ id: String, version: String) {
        lock.lock()
        sessions[id] = Session(protocolVersion: version)
        lock.unlock()
    }

    private func session(_ id: String) -> Session? {
        lock.lock()
        defer { lock.unlock() }
        return sessions[id]
    }

    private func forget(_ id: String) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return sessions.removeValue(forKey: id) != nil
    }

    private struct Request {
        var method: String
        var path: String
        var headers: [String: String]
        var body: Data
    }

    private func readRequest(_ fd: Int32) -> Request? {
        var buffer = Data()
        let deadline = Date().addingTimeInterval(15)
        while Date() < deadline && isRunning {
            if let split = splitHeader(buffer) {
                guard let text = String(data: split.header, encoding: .utf8) else { return nil }
                let lines = text.split(separator: "\r\n", omittingEmptySubsequences: false)
                guard let first = lines.first else { return nil }
                let parts = first.split(separator: " ")
                guard parts.count >= 2 else { return nil }
                var headers: [String: String] = [:]
                for line in lines.dropFirst() where line.contains(":") {
                    guard let colon = line.firstIndex(of: ":") else { continue }
                    let key = line[..<colon].trimmingCharacters(in: .whitespaces).lowercased()
                    let value = line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces)
                    headers[String(key)] = String(value)
                }
                let length = Int(headers["content-length"] ?? "") ?? 0
                if length < 0 || length > 2_000_000 { return nil }
                var body = split.rest
                while body.count < length && Date() < deadline && isRunning {
                    switch readChunk(fd, max: 8192, timeoutMs: 200) {
                    case .data(let chunk): body.append(chunk)
                    case .timeout: continue
                    case .closed: return nil
                    }
                }
                if body.count < length { return nil }
                var path = String(parts[1])
                if let query = path.firstIndex(of: "?") { path = String(path[..<query]) }
                if path.count > 1, path.hasSuffix("/") { path.removeLast() }
                return Request(method: String(parts[0]).uppercased(), path: path, headers: headers, body: Data(body.prefix(length)))
            }
            if buffer.count > 65_536 { return nil }
            switch readChunk(fd, max: 4096, timeoutMs: 200) {
            case .data(let chunk): buffer.append(chunk)
            case .timeout: continue
            case .closed: return nil
            }
        }
        return nil
    }

    private func splitHeader(_ data: Data) -> (header: Data, rest: Data)? {
        let marker = Data([13, 10, 13, 10])
        guard let range = data.range(of: marker) else { return nil }
        return (data.subdata(in: 0..<range.lowerBound), data.subdata(in: range.upperBound..<data.count))
    }

    private enum Chunk { case data(Data), timeout, closed }

    private func readChunk(_ fd: Int32, max: Int, timeoutMs: Int) -> Chunk {
        var item = pollfd(fd: fd, events: Int16(POLLIN), revents: 0)
        let waited = poll(&item, 1, Int32(timeoutMs))
        if waited == 0 { return .timeout }
        if waited < 0 { return errno == EINTR ? .timeout : .closed }
        var storage = [UInt8](repeating: 0, count: max)
        let count = recv(fd, &storage, storage.count, 0)
        if count < 0 { return errno == EINTR ? .timeout : .closed }
        if count == 0 { return .closed }
        return .data(Data(storage.prefix(count)))
    }

    private func hostAllowed(_ host: String?) -> Bool {
        guard let host else { return false }
        let value = host.trimmingCharacters(in: .whitespaces).lowercased()
        if value == "127.0.0.1" || value == "localhost" { return true }
        return value.hasPrefix("127.0.0.1:") || value.hasPrefix("localhost:") || value.hasPrefix("[::1]:")
    }

    private func originAllowed(_ origin: String) -> Bool {
        if origin.isEmpty || origin == "null" { return true }
        guard let url = URL(string: origin), let host = url.host?.lowercased() else { return false }
        return host == "localhost" || host == "127.0.0.1" || host == "::1"
    }

    private func requestMethod(_ body: Data) -> String {
        guard let object = try? JSONSerialization.jsonObject(with: body) as? [String: Any] else { return "" }
        return object["method"] as? String ?? ""
    }

    private func protocolVersion(_ body: Data) -> String? {
        guard let object = try? JSONSerialization.jsonObject(with: body) as? [String: Any],
              let params = object["params"] as? [String: Any] else { return nil }
        return params["protocolVersion"] as? String
    }

    private func rpcError(_ id: JSONRPCMessage.ID?, _ code: Int, _ message: String) -> String {
        JSONRPCMessage.error(id: id, code: code, message: message)
    }

    private func cors(_ headers: [String: String]) -> [String: String] {
        var fields = [
            "Access-Control-Allow-Methods": "GET, POST, DELETE, OPTIONS",
            "Access-Control-Allow-Headers": "Content-Type, Accept, Mcp-Session-Id, MCP-Protocol-Version, Last-Event-ID",
            "Access-Control-Expose-Headers": "Mcp-Session-Id, MCP-Protocol-Version",
        ]
        if let origin = headers["origin"], originAllowed(origin) {
            fields["Access-Control-Allow-Origin"] = origin
        }
        return fields
    }

    private func writeJSON(_ fd: Int32, status: Int, reason: String, body: String, session: String?, version: String?, headers: [String: String] = [:]) {
        var extra = cors(headers)
        extra["Content-Type"] = "application/json"
        if let session { extra["Mcp-Session-Id"] = session }
        if let version { extra["MCP-Protocol-Version"] = version }
        writeRaw(fd, status: status, reason: reason, extra: extra, body: Data(body.utf8))
    }

    private func writeRaw(_ fd: Int32, status: Int, reason: String, extra: [String: String], body: Data) {
        var head = "HTTP/1.1 \(status) \(reason)\r\n"
        var fields = extra
        fields["Content-Length"] = "\(body.count)"
        fields["Connection"] = "close"
        for key in fields.keys.sorted() {
            head += "\(key): \(fields[key] ?? "")\r\n"
        }
        head += "\r\n"
        var payload = Data(head.utf8)
        payload.append(body)
        _ = sendAll(fd, payload)
    }

    private func sendAll(_ fd: Int32, _ data: Data) -> Bool {
        var sent = 0
        while sent < data.count {
            let count = data.withUnsafeBytes { raw -> Int in
                guard let base = raw.baseAddress else { return -1 }
                #if canImport(Darwin)
                return send(fd, base.advanced(by: sent), data.count - sent, 0)
                #else
                return send(fd, base.advanced(by: sent), data.count - sent, Int32(MSG_NOSIGNAL))
                #endif
            }
            if count < 0 {
                if errno == EINTR { continue }
                return false
            }
            if count == 0 { return false }
            sent += count
        }
        return true
    }
}
