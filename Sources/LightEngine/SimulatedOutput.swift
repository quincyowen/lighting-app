import Foundation

/// What the desk should open. A missing Art-Net or sACN target becomes simulated output
/// so the console still renders and never waits on a node that is not there.
public enum DeskOutputPlan: Equatable {
    case loopback
    case simulated(String)
    case artnet(host: String, offset: Int)
    case sacnUnicast(host: String, priority: Int, sourceName: String)
    case sacnMulticast(priority: Int, sourceName: String)

    public var note: String {
        switch self {
        case .loopback:
            return "Loopback — no network DMX"
        case .simulated(let reason):
            return reason
        case .artnet(let host, _):
            return "Art-Net \(host)"
        case .sacnUnicast(let host, _, _):
            return "sACN \(host)"
        case .sacnMulticast:
            return "sACN multicast"
        }
    }

    public var transmits: Bool {
        switch self {
        case .loopback, .simulated:
            return false
        case .artnet, .sacnUnicast, .sacnMulticast:
            return true
        }
    }
}

protocol ReportsOutputError: AnyObject {
    var lastError: String? { get }
}

extension ArtNetOutput: ReportsOutputError {}
extension SACNOutput: ReportsOutputError {}

/// Keeps the last DMX frame in memory and does not open a socket.
public final class SimulatedOutput: DMXOutput {
    public let note: String
    public private(set) var universes: [Int: [UInt8]] = [:]
    public private(set) var frames = 0
    public private(set) var lastTime: Double = 0

    public init(note: String = "Simulated output") {
        self.note = note
    }

    public func send(universes: [Int: [UInt8]], at time: Double) {
        self.universes = universes
        frames += 1
        lastTime = time
    }

    public func close() {}
}

/// Records every frame, then forwards to a network output without making the caller wait.
/// If a send is still in flight, the new network packet is dropped and the capture still updates.
public final class GuardedOutput: DMXOutput {
    public let capture: SimulatedOutput
    public let network: DMXOutput?
    private let gate = NSLock()
    private let errorLock = NSLock()
    private var storedError: String?
    private let sendQueue = DispatchQueue(label: "lightengine.guarded-output")

    public init(network: DMXOutput?, note: String) {
        self.network = network
        capture = SimulatedOutput(note: note)
    }

    public var lastError: String? {
        errorLock.lock()
        defer { errorLock.unlock() }
        return storedError
    }

    public func send(universes: [Int: [UInt8]], at time: Double) {
        capture.send(universes: universes, at: time)
        guard let network else { return }
        guard gate.try() else { return }
        sendQueue.async {
            network.send(universes: universes, at: time)
            let error = (network as? ReportsOutputError)?.lastError
            self.errorLock.lock()
            self.storedError = error
            self.errorLock.unlock()
            self.gate.unlock()
        }
    }

    public func close() {
        sendQueue.sync {
            self.network?.close()
        }
    }
}

public enum DeskOutput {
    public static func plan(_ settings: ShowSettings) -> DeskOutputPlan {
        if settings.simulateOutput {
            return .simulated("Simulated output — Art-Net and sACN are not sent")
        }
        switch settings.outputProtocol {
        case .loopback:
            return .loopback
        case .artnet:
            let host = settings.outputHost.trimmingCharacters(in: .whitespaces)
            guard IPKind.kind(host) != "invalid" else {
                return .simulated("No Art-Net target — simulated output")
            }
            return .artnet(host: host, offset: settings.artNetUniverseOffset)
        case .sacn:
            if settings.sacnMulticast {
                return .sacnMulticast(priority: settings.sacnPriority, sourceName: settings.sacnSourceName)
            }
            let host = settings.outputHost.trimmingCharacters(in: .whitespaces)
            guard IPKind.kind(host) != "invalid" else {
                return .simulated("No sACN target — simulated output")
            }
            return .sacnUnicast(host: host, priority: settings.sacnPriority, sourceName: settings.sacnSourceName)
        }
    }

    public static func open(_ settings: ShowSettings) -> DMXOutput {
        open(plan(settings))
    }

    public static func open(_ plan: DeskOutputPlan) -> DMXOutput {
        switch plan {
        case .loopback:
            return LoopbackOutput()
        case .simulated(let note):
            return SimulatedOutput(note: note)
        case .artnet(let host, let offset):
            return guarding(
                try? ArtNetOutput(host: host, port: ArtNet.port, universeOffset: offset),
                note: plan.note,
                failure: "Art-Net socket unavailable — simulated output"
            )
        case .sacnUnicast(let host, let priority, let sourceName):
            return guarding(
                try? SACNOutput(host: host, multicast: false, priority: priorityByte(priority), sourceName: sourceName),
                note: plan.note,
                failure: "sACN socket unavailable — simulated output"
            )
        case .sacnMulticast(let priority, let sourceName):
            return guarding(
                try? SACNOutput(host: nil, multicast: true, priority: priorityByte(priority), sourceName: sourceName),
                note: plan.note,
                failure: "sACN socket unavailable — simulated output"
            )
        }
    }

    /// Wraps a live socket so a missing or slow target cannot stall the frame clock.
    public static func guarding(
        _ network: DMXOutput?,
        note: String,
        failure: String = "Output unavailable — simulated output"
    ) -> DMXOutput {
        guard let network else { return SimulatedOutput(note: failure) }
        return GuardedOutput(network: network, note: note)
    }

    private static func priorityByte(_ priority: Int) -> UInt8 {
        UInt8(min(200, max(0, priority)))
    }
}
