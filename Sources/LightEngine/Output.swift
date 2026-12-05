import Foundation

public protocol DMXOutput: AnyObject {
    func send(universes: [Int: [UInt8]], at time: Double)
    func close()
}

/// Sends one frame to every destination. Used so a visualiser can listen beside the desk.
public final class FanoutOutput: DMXOutput {
    public let outputs: [DMXOutput]

    public init(_ outputs: [DMXOutput]) {
        self.outputs = outputs
    }

    public func send(universes: [Int: [UInt8]], at time: Double) {
        for output in outputs {
            output.send(universes: universes, at: time)
        }
    }

    public func close() {
        for output in outputs { output.close() }
    }
}

/// How a BlenderDMX universe lines up with a show universe.
/// Art-Net's first universe is 0. sACN's first universe is 1. The Storm10 port map is not part of this.
public enum BlenderDMXLink {
    public static func artNetPortAddress(showUniverse: Int) -> Int {
        max(0, showUniverse - 1)
    }

    public static func sacnUniverse(showUniverse: Int) -> Int {
        max(1, showUniverse)
    }
}

public final class LoopbackOutput: DMXOutput {
    public private(set) var universes: [Int: [UInt8]] = [:]
    public private(set) var frames = 0
    public var recordHistory = false
    public private(set) var history: [(time: Double, universes: [Int: [UInt8]])] = []

    public init() {}

    public func send(universes: [Int: [UInt8]], at time: Double) {
        self.universes = universes
        frames += 1
        if recordHistory {
            history.append((time, universes))
        }
    }

    public func close() {}
}

public final class ArtNetOutput: DMXOutput {
    public let host: String
    public let port: UInt16
    /// Added to the show universe to form the Art-Net port-address.
    public var universeOffset: Int
    public private(set) var packetsSent = 0
    public private(set) var lastError: String?
    private let socket: UDPSocket
    private var sequences: [Int: UInt8] = [:]

    public init(host: String, port: UInt16 = ArtNet.port, universeOffset: Int = -1) throws {
        self.host = host
        self.port = port
        self.universeOffset = universeOffset
        socket = try UDPSocket()
        socket.setNonBlocking()
    }

    public func send(universes: [Int: [UInt8]], at time: Double) {
        for universe in universes.keys.sorted() {
            guard let slots = universes[universe] else { continue }
            let sequence = nextSequence(universe)
            let packet = ArtNet.encodeDMX(
                portAddress: universe + universeOffset,
                sequence: sequence,
                data: slots
            )
            do {
                try socket.send(packet, to: host, port: port)
                packetsSent += 1
            } catch {
                lastError = (error as? LightError)?.message ?? String(describing: error)
            }
        }
    }

    public func close() { socket.close() }

    private func nextSequence(_ universe: Int) -> UInt8 {
        let current = sequences[universe] ?? 0
        let next: UInt8 = current >= 255 ? 1 : current + 1
        sequences[universe] = next
        return next
    }
}

public final class SACNOutput: DMXOutput {
    public let unicastHost: String?
    public let multicast: Bool
    public var priority: UInt8
    public var universePriorities: [Int: UInt8] = [:]
    public var sourceName: String
    public let cid: [UInt8]
    public private(set) var packetsSent = 0
    public private(set) var lastError: String?
    private let socket: UDPSocket
    private var sequences: [Int: UInt8] = [:]

    public init(
        host: String? = nil,
        multicast: Bool,
        priority: UInt8 = SACN.defaultPriority,
        sourceName: String = "LightEngine",
        cid: UUID = UUID()
    ) throws {
        if !multicast && (host == nil || host?.isEmpty == true) {
            throw LightError("sACN unicast needs an IPv4 address")
        }
        unicastHost = host
        self.multicast = multicast
        self.priority = min(priority, 200)
        self.sourceName = sourceName
        self.cid = uuidBytes(cid)
        socket = try UDPSocket()
        socket.setNonBlocking()
        if multicast {
            try socket.setMulticastTTL(20)
        }
    }

    public func send(universes: [Int: [UInt8]], at time: Double) {
        for universe in universes.keys.sorted() {
            guard let slots = universes[universe] else { continue }
            let sequence = nextSequence(universe)
            let packet = SACN.encode(
                universe: universe,
                slots: slots,
                sequence: sequence,
                priority: universePriorities[universe] ?? priority,
                sourceName: sourceName,
                cid: cid
            )
            let destination: String
            if multicast {
                destination = SACN.multicastAddress(universe: universe)
            } else if let unicastHost {
                destination = unicastHost
            } else {
                continue
            }
            do {
                try socket.send(packet, to: destination, port: SACN.port)
                packetsSent += 1
            } catch {
                lastError = (error as? LightError)?.message ?? String(describing: error)
            }
        }
    }

    public func close() { socket.close() }

    private func nextSequence(_ universe: Int) -> UInt8 {
        let next = sequences[universe] ?? 0
        sequences[universe] = next &+ 1
        return next
    }
}

func uuidBytes(_ uuid: UUID) -> [UInt8] {
    let bytes = uuid.uuid
    return [
        bytes.0, bytes.1, bytes.2, bytes.3,
        bytes.4, bytes.5, bytes.6, bytes.7,
        bytes.8, bytes.9, bytes.10, bytes.11,
        bytes.12, bytes.13, bytes.14, bytes.15,
    ]
}
