import Foundation
import LightEngine

/// Remaps show universes onto node ports before the protocol encoder runs.
/// An ENTTEC Storm10 port is 1-based. Art-Net then applies the show offset
/// (default -1, so port 1 is Art-Net port-address 0). sACN uses the port number
/// as the universe.
final class RoutingOutput: DMXOutput {
    let inner: DMXOutput
    var universeMap: [Int: Int]
    /// Visualiser stream. It receives show universes, not Storm10 port numbers.
    var mirror: DMXOutput?

    init(inner: DMXOutput, universeMap: [Int: Int], mirror: DMXOutput? = nil) {
        self.inner = inner
        self.universeMap = universeMap
        self.mirror = mirror
    }

    func send(universes: [Int: [UInt8]], at time: Double) {
        mirror?.send(universes: universes, at: time)
        var routed: [Int: [UInt8]] = [:]
        for (universe, slots) in universes {
            let destination = universeMap[universe] ?? universe
            routed[destination] = slots
        }
        inner.send(universes: routed, at: time)
    }

    func close() { inner.close() }

    var lastError: String? {
        if let guarded = inner as? GuardedOutput { return guarded.lastError }
        if let artnet = inner as? ArtNetOutput { return artnet.lastError }
        if let sacn = inner as? SACNOutput { return sacn.lastError }
        return nil
    }

    var loopback: LoopbackOutput? { inner as? LoopbackOutput }

    /// Universes after the Storm10 port map, which is what a node would receive.
    var capturedUniverses: [Int: [UInt8]] {
        if let loopback { return loopback.universes }
        if let simulated = inner as? SimulatedOutput { return simulated.universes }
        if let guarded = inner as? GuardedOutput { return guarded.capture.universes }
        return [:]
    }
}

enum OutputFactory {
    /// Never throws. A missing address, a refused socket, or Simulated output keeps the frame on this Mac.
    static func make(for show: Show) -> RoutingOutput {
        var map: [Int: Int] = [:]
        for entry in show.settings.storm10 where entry.universe >= 1 {
            map[entry.universe] = min(10, max(1, entry.port))
        }
        let mirror = visualizer(for: show)
        let inner = DeskOutput.open(show.settings)
        return RoutingOutput(inner: inner, universeMap: map, mirror: mirror)
    }

    /// Art-Net universe 0 is show universe 1. sACN uses the show universe number. Neither is remapped onto the Storm10.
    /// A bad visualizer address is skipped. It does not stop the desk.
    private static func visualizer(for show: Show) -> DMXOutput? {
        let host = show.settings.visualizerHost.trimmingCharacters(in: .whitespaces)
        guard IPKind.kind(host) != "invalid" else { return nil }
        switch show.settings.visualizer {
        case .none:
            return nil
        case .artnet:
            guard let artnet = try? ArtNetOutput(host: host, port: ArtNet.port, universeOffset: -1) else { return nil }
            return DeskOutput.guarding(artnet, note: "Visualizer Art-Net \(host)")
        case .sacn:
            let priority = UInt8(min(200, max(0, show.settings.sacnPriority)))
            guard let sacn = try? SACNOutput(host: host, multicast: false, priority: priority, sourceName: show.settings.sacnSourceName) else { return nil }
            return DeskOutput.guarding(sacn, note: "Visualizer sACN \(host)")
        }
    }
}
