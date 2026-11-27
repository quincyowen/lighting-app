import CoreMIDI
import Darwin
import Foundation

/// CoreMIDI note input. ProPresenter macros and Ableton MIDI clips both show up as sources.
final class MIDIInput {
    var onEvent: ((Int, Int, Int, Bool) -> Void)?
    var onControl: ((Int, Int, Int) -> Void)?
    var onProgram: ((Int, Int) -> Void)?
    /// Whole SysEx packets, e.g. MIDI Show Control.
    var onSysEx: (([UInt8]) -> Void)?
    var onSourcesChanged: ((Int) -> Void)?
    private(set) var sourceCount = 0
    private var client = MIDIClientRef()
    private var port = MIDIPortRef()
    private var started = false

    func start() {
        guard !started else {
            connectSources()
            return
        }
        let status = MIDIClientCreateWithBlock("Lighting" as CFString, &client) { [weak self] _ in
            self?.connectSources()
        }
        guard status == noErr else { return }
        let portStatus = MIDIInputPortCreateWithBlock(client, "Lighting In" as CFString, &port) { [weak self] packetList, _ in
            self?.parse(packetList)
        }
        guard portStatus == noErr else { return }
        started = true
        connectSources()
    }

    func stop() {
        if port != 0 { MIDIPortDispose(port); port = 0 }
        if client != 0 { MIDIClientDispose(client); client = 0 }
        started = false
    }

    func connectSources() {
        guard port != 0 else { return }
        let count = MIDIGetNumberOfSources()
        for index in 0..<count {
            MIDIPortConnectSource(port, MIDIGetSource(index), nil)
        }
        sourceCount = count
        onSourcesChanged?(count)
    }

    private func parse(_ packetList: UnsafePointer<MIDIPacketList>) {
        let count = Int(packetList.pointee.numPackets)
        guard count > 0 else { return }
        let base = UnsafeMutableRawPointer(mutating: packetList)
        let offset = MemoryLayout.offset(of: \MIDIPacketList.packet) ?? 0
        var packet = base.advanced(by: offset).assumingMemoryBound(to: MIDIPacket.self)
        for _ in 0..<count {
            emit(packet.pointee)
            packet = UnsafeMutablePointer(mutating: MIDIPacketNext(packet))
        }
    }

    private func emit(_ packet: MIDIPacket) {
        let length = Int(packet.length)
        guard length > 0 else { return }
        let bytes: [UInt8] = withUnsafePointer(to: packet.data) { pointer in
            pointer.withMemoryRebound(to: UInt8.self, capacity: max(length, 1)) { rebound in
                Array(UnsafeBufferPointer(start: rebound, count: length))
            }
        }
        if bytes.first == 0xF0 {
            onSysEx?(bytes)
            return
        }
        var index = 0
        var status: UInt8 = 0
        while index < bytes.count {
            let byte = bytes[index]
            if byte & 0x80 != 0 {
                status = byte
                index += 1
                if status < 0xF0 && index + 1 >= bytes.count { continue }
            }
            let kind = status & 0xF0
            let channel = Int(status & 0x0F) + 1
            if kind == 0xC0 {
                guard index < bytes.count else { break }
                let program = Int(bytes[index])
                index += 1
                onProgram?(channel, program)
                continue
            }
            if kind == 0xB0 {
                guard index + 1 < bytes.count else { break }
                let controller = Int(bytes[index])
                let value = Int(bytes[index + 1])
                index += 2
                onControl?(channel, controller, value)
                continue
            }
            guard kind == 0x90 || kind == 0x80 else {
                index += 1
                continue
            }
            guard index + 1 < bytes.count else { break }
            let note = Int(bytes[index])
            let velocity = Int(bytes[index + 1])
            index += 2
            let noteOn = kind == 0x90 && velocity > 0
            onEvent?(channel, note, velocity, noteOn)
        }
    }
}

/// OSC 1.0 over UDP. Packets are handed to `Engine.handleOSC`.
final class OSCListener {
    var onPacket: ((Data) -> Void)?
    var onState: ((String) -> Void)?
    private var fd: Int32 = -1
    private var running = false
    private let lock = NSLock()

    func start(port: Int) {
        stop()
        let socketFD = socket(AF_INET, SOCK_DGRAM, IPPROTO_UDP)
        guard socketFD >= 0 else {
            onState?("OSC socket failed")
            return
        }
        var reuse: Int32 = 1
        setsockopt(socketFD, SOL_SOCKET, SO_REUSEADDR, &reuse, socklen_t(MemoryLayout<Int32>.size))
        var address = sockaddr_in()
        address.sin_family = sa_family_t(AF_INET)
        address.sin_port = in_port_t(UInt16(clamping: port)).bigEndian
        address.sin_addr.s_addr = in_addr_t(INADDR_ANY)
        let bound = withUnsafePointer(to: &address) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { rebound in
                bind(socketFD, rebound, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        guard bound == 0 else {
            Darwin.close(socketFD)
            onState?("OSC port \(port) is in use")
            return
        }
        lock.lock()
        fd = socketFD
        running = true
        lock.unlock()
        onState?("OSC listening on UDP \(port)")
        Thread.detachNewThread { [weak self] in
            self?.loop()
        }
    }

    func stop() {
        lock.lock()
        running = false
        let socketFD = fd
        fd = -1
        lock.unlock()
        if socketFD >= 0 { Darwin.close(socketFD) }
    }

    private func loop() {
        var buffer = [UInt8](repeating: 0, count: 4096)
        while true {
            lock.lock()
            let socketFD = fd
            let active = running
            lock.unlock()
            if !active || socketFD < 0 { break }
            var item = pollfd(fd: socketFD, events: Int16(POLLIN), revents: 0)
            let waited = poll(&item, 1, 200)
            if waited <= 0 { continue }
            let count = recv(socketFD, &buffer, buffer.count, 0)
            if count > 0 {
                onPacket?(Data(buffer.prefix(count)))
            }
        }
    }
}
