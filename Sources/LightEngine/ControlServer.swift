import Foundation
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// HTTP and WebSocket control server. It binds to 127.0.0.1 and never to a public address.
public final class ControlServer {
    public static let defaultHost = "127.0.0.1"
    public static let defaultPort = 8721

    public let host: String
    public private(set) var port: Int
    private let handler: (ControlRequest) -> ControlResponse
    private let lock = NSLock()
    private let writeLock = NSLock()
    private var listener: Int32 = -1
    private var running = false
    private var stopped = true
    private var clients: [Client] = []
    private var lastEvent: Data?
    private var thread: Thread?

    public init(
        host: String = ControlServer.defaultHost,
        port: Int = ControlServer.defaultPort,
        handler: @escaping (ControlRequest) -> ControlResponse
    ) {
        self.host = host
        self.port = port
        self.handler = handler
    }

    public convenience init(engine: Engine, host: String = ControlServer.defaultHost, port: Int = ControlServer.defaultPort, token: String = "") {
        self.init(host: host, port: port) { request in
            ControlRouter.handle(request, engine: engine, token: token)
        }
    }

    deinit { stop() }

    public func start() throws {
        guard host == Self.defaultHost else {
            throw LightError("Control API only binds to \(Self.defaultHost)")
        }
        lock.lock()
        if running {
            lock.unlock()
            return
        }
        lock.unlock()
        signal(SIGPIPE, SIG_IGN)
        let fd = try openListener(port: port)
        lock.lock()
        listener = fd
        port = boundPort(fd)
        running = true
        stopped = false
        lock.unlock()
        let thread = Thread { [weak self] in
            self?.loop()
        }
        thread.name = "lighting-control"
        self.thread = thread
        thread.start()
    }

    public func stop() {
        lock.lock()
        running = false
        let fd = listener
        listener = -1
        let open = clients
        clients = []
        lock.unlock()
        if fd >= 0 {
            shutdown(fd, Int32(SHUT_RDWR))
            close(fd)
        }
        for client in open {
            shutdown(client.fd, Int32(SHUT_RDWR))
            close(client.fd)
        }
        let deadline = Date().addingTimeInterval(1.5)
        while Date() < deadline {
            lock.lock()
            let done = stopped
            lock.unlock()
            if done { break }
            Thread.sleep(forTimeInterval: 0.02)
        }
    }

    /// Push a state event to every WebSocket client. Identical payloads are skipped.
    public func publish(_ event: Data) {
        lock.lock()
        guard running else {
            lock.unlock()
            return
        }
        if event == lastEvent {
            lock.unlock()
            return
        }
        lastEvent = event
        let sockets = clients.filter(\.webSocket).map(\.fd)
        lock.unlock()
        let frame = Data(WebSocketFrame.encode(opcode: WebSocketFrame.text, payload: [UInt8](event)))
        for fd in sockets {
            writeAll(fd, frame)
        }
    }

    private func loop() {
        defer {
            lock.lock()
            stopped = true
            running = false
            lock.unlock()
        }
        while true {
            lock.lock()
            let active = running
            let listenFD = listener
            let watched = clients.map(\.fd)
            lock.unlock()
            if !active || listenFD < 0 { break }
            var polls = [pollfd]()
            polls.reserveCapacity(watched.count + 1)
            polls.append(pollfd(fd: listenFD, events: Int16(POLLIN), revents: 0))
            for fd in watched {
                polls.append(pollfd(fd: fd, events: Int16(POLLIN), revents: 0))
            }
            let ready = polls.withUnsafeMutableBufferPointer { buffer -> Int32 in
                guard let base = buffer.baseAddress else { return -1 }
                return poll(base, nfds_t(buffer.count), 200)
            }
            if ready < 0 {
                if errno == EINTR { continue }
                break
            }
            if ready == 0 { continue }
            if polls[0].revents & Int16(POLLIN) != 0 { acceptClients(listenFD) }
            for index in 1..<polls.count {
                let flags = polls[index].revents
                let interest = Int16(POLLIN) | Int16(POLLHUP) | Int16(POLLERR)
                if flags & interest != 0 {
                    readClient(polls[index].fd)
                }
            }
        }
    }

    private func acceptClients(_ listenFD: Int32) {
        while true {
            var address = sockaddr_in()
            var length = socklen_t(MemoryLayout<sockaddr_in>.size)
            let fd = withUnsafeMutablePointer(to: &address) { pointer in
                pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { rebound in
                    accept(listenFD, rebound, &length)
                }
            }
            if fd < 0 {
                if errno == EINTR { continue }
                return
            }
            if address.sin_addr.s_addr != inet_addr(Self.defaultHost) {
                close(fd)
                continue
            }
            configure(fd)
            lock.lock()
            clients.append(Client(fd: fd))
            lock.unlock()
        }
    }

    private func readClient(_ fd: Int32) {
        guard var client = take(fd) else { return }
        switch readSome(fd) {
        case .waiting:
            return
        case .closed:
            drop(fd)
            return
        case .bytes(let chunk):
            client.buffer.append(contentsOf: chunk)
        }
        if client.buffer.count > 1_048_576 {
            drop(fd)
            return
        }
        if client.webSocket {
            if !consumeFrames(&client) {
                drop(fd)
                return
            }
            replace(client)
            return
        }
        guard let headerEnd = HTTPRequestHead.headerEnd(client.buffer) else {
            replace(client)
            return
        }
        let head = String(bytes: client.buffer[..<headerEnd], encoding: .utf8) ?? ""
        guard let parsed = HTTPRequestHead.parse(head) else {
            writeHTTP(fd, status: 400, body: Data("{\"ok\":false,\"error\":\"Bad request\"}".utf8))
            drop(fd)
            return
        }
        if parsed.contentLength > 1_048_576 {
            writeHTTP(fd, status: 413, body: Data("{\"ok\":false,\"error\":\"Payload too large\"}".utf8))
            drop(fd)
            return
        }
        let total = headerEnd + parsed.contentLength
        if client.buffer.count < total {
            replace(client)
            return
        }
        let body = Data(client.buffer[headerEnd..<total])
        client.buffer.removeFirst(total)
        let request = ControlRequest(
            method: parsed.method,
            path: parsed.path,
            query: parsed.query,
            headers: parsed.headers,
            body: body
        )
        let upgrade = parsed.headers["upgrade"]?.lowercased() == "websocket" && parsed.path == ControlRouter.eventsPath
        let response = handler(request)
        if upgrade && response.status == 200 {
            let key = parsed.headers["sec-websocket-key"] ?? ""
            guard !key.isEmpty else {
                writeHTTP(fd, status: 400, body: Data("{\"ok\":false,\"error\":\"Missing WebSocket key\"}".utf8))
                drop(fd)
                return
            }
            let handshake = Data(WebSocketHandshake.response(clientKey: key).utf8)
            writeAll(fd, handshake)
            client.webSocket = true
            client.authorization = parsed.headers["authorization"]
            let state = stateEvent(authorization: client.authorization)
            writeAll(fd, Data(WebSocketFrame.encode(opcode: WebSocketFrame.text, payload: [UInt8](state))))
            if !consumeFrames(&client) {
                drop(fd)
                return
            }
            replace(client)
            return
        }
        writeHTTP(fd, status: response.status, body: response.body)
        drop(fd)
    }

    private func consumeFrames(_ client: inout Client) -> Bool {
        while let decoded = WebSocketFrame.decode(client.buffer) {
            client.buffer.removeFirst(decoded.consumed)
            let frame = decoded.frame
            if frame.opcode == WebSocketFrame.close { return false }
            if frame.opcode == WebSocketFrame.ping {
                writeAll(client.fd, Data(WebSocketFrame.encode(opcode: WebSocketFrame.pong, payload: frame.payload)))
                continue
            }
            guard frame.opcode == WebSocketFrame.text, let text = String(bytes: frame.payload, encoding: .utf8) else { continue }
            let request: ControlRequest
            switch ControlRouter.request(fromSocketText: text) {
            case .success(let parsed):
                var parsed = parsed
                if let authorization = client.authorization {
                    parsed.headers["authorization"] = authorization
                }
                request = parsed
            case .failure(let error):
                let body = Data("{\"ok\":false,\"error\":\"\(escape(error.message))\"}".utf8)
                let envelope = ControlRouter.resultEnvelope(status: 400, body: body)
                writeAll(client.fd, Data(WebSocketFrame.encode(opcode: WebSocketFrame.text, payload: [UInt8](envelope))))
                continue
            }
            let response = handler(request)
            let envelope = ControlRouter.resultEnvelope(status: response.status, body: response.body)
            writeAll(client.fd, Data(WebSocketFrame.encode(opcode: WebSocketFrame.text, payload: [UInt8](envelope))))
            if response.status == 200 {
                publish(stateEvent(authorization: client.authorization))
            }
        }
        return true
    }

    private func stateEvent(authorization: String?) -> Data {
        var headers: [String: String] = [:]
        if let authorization { headers["authorization"] = authorization }
        let response = handler(ControlRequest(method: "GET", path: "/api/v1/state", headers: headers))
        return ControlRouter.stateEnvelope(body: response.body)
    }

    private func take(_ fd: Int32) -> Client? {
        lock.lock()
        defer { lock.unlock() }
        return clients.first { $0.fd == fd }
    }

    private func replace(_ client: Client) {
        lock.lock()
        if let index = clients.firstIndex(where: { $0.fd == client.fd }) {
            clients[index] = client
        }
        lock.unlock()
    }

    private func drop(_ fd: Int32) {
        lock.lock()
        clients.removeAll { $0.fd == fd }
        lock.unlock()
        close(fd)
    }

    private func writeHTTP(_ fd: Int32, status: Int, body: Data) {
        let reason = status == 200 ? "OK" : (status == 401 ? "Unauthorized" : (status == 404 ? "Not Found" : "Error"))
        var head = "HTTP/1.1 \(status) \(reason)\r\nContent-Type: application/json\r\nContent-Length: \(body.count)\r\nConnection: close\r\n\r\n"
        var bytes = Data(head.utf8)
        bytes.append(body)
        writeAll(fd, bytes)
    }

    private func writeAll(_ fd: Int32, _ data: Data) {
        writeLock.lock()
        defer { writeLock.unlock() }
        data.withUnsafeBytes { raw in
            guard let base = raw.baseAddress else { return }
            var sent = 0
            var spins = 0
            while sent < raw.count && spins < 50 {
                let count = send(fd, base.advanced(by: sent), raw.count - sent, sendFlags)
                if count > 0 {
                    sent += count
                    continue
                }
                if count < 0 && errno == EINTR { continue }
                if count < 0 && (errno == EAGAIN || errno == EWOULDBLOCK) {
                    var item = pollfd(fd: fd, events: Int16(POLLOUT), revents: 0)
                    _ = poll(&item, 1, 200)
                    spins += 1
                    continue
                }
                return
            }
        }
    }

    private func readSome(_ fd: Int32) -> ReadChunk {
        var storage = [UInt8](repeating: 0, count: 8192)
        let count = storage.withUnsafeMutableBytes { raw -> Int in
            guard let base = raw.baseAddress else { return -1 }
            return recv(fd, base, raw.count, 0)
        }
        if count < 0 {
            if errno == EINTR || errno == EAGAIN || errno == EWOULDBLOCK { return .waiting }
            return .closed
        }
        if count == 0 { return .closed }
        return .bytes(Array(storage.prefix(count)))
    }

    private func openListener(port: Int) throws -> Int32 {
        #if canImport(Darwin)
        let fd = socket(AF_INET, SOCK_STREAM, 0)
        #else
        let fd = socket(AF_INET, Int32(SOCK_STREAM.rawValue), 0)
        #endif
        if fd < 0 { throw LightError("Control API could not open a socket: \(String(cString: strerror(errno)))") }
        var reuse: Int32 = 1
        setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &reuse, socklen_t(MemoryLayout<Int32>.size))
        var address = sockaddr_in()
        address.sin_family = sa_family_t(AF_INET)
        address.sin_port = in_port_t(UInt16(clamping: port)).bigEndian
        address.sin_addr = in_addr(s_addr: inet_addr(Self.defaultHost))
        let bound = withUnsafePointer(to: &address) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { rebound in
                bind(fd, rebound, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        if bound != 0 || listen(fd, 16) != 0 {
            let message = String(cString: strerror(errno))
            close(fd)
            throw LightError("Control API could not listen on \(Self.defaultHost):\(port): \(message)")
        }
        configure(fd)
        return fd
    }

    private func configure(_ fd: Int32) {
        var one: Int32 = 1
        #if canImport(Darwin)
        setsockopt(fd, SOL_SOCKET, SO_NOSIGPIPE, &one, socklen_t(MemoryLayout<Int32>.size))
        #endif
        setsockopt(fd, Int32(IPPROTO_TCP), TCP_NODELAY, &one, socklen_t(MemoryLayout<Int32>.size))
        let flags = fcntl(fd, F_GETFL, 0)
        if flags >= 0 { _ = fcntl(fd, F_SETFL, flags | O_NONBLOCK) }
    }

    private func boundPort(_ fd: Int32) -> Int {
        var address = sockaddr_in()
        var length = socklen_t(MemoryLayout<sockaddr_in>.size)
        let result = withUnsafeMutablePointer(to: &address) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { rebound in
                getsockname(fd, rebound, &length)
            }
        }
        if result != 0 { return port }
        return Int(UInt16(bigEndian: address.sin_port))
    }

    private func escape(_ text: String) -> String {
        text.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"")
    }
}

private enum ReadChunk {
    case bytes([UInt8])
    case waiting
    case closed
}

private struct Client {
    var fd: Int32
    var buffer: [UInt8] = []
    var webSocket = false
    var authorization: String?
}

#if canImport(Darwin)
private let sendFlags: Int32 = 0
#else
private let sendFlags = Int32(MSG_NOSIGNAL)
#endif
