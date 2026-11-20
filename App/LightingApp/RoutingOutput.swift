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
        if let artnet = inner as? ArtNetOutput { return artnet.lastError }
        if let sacn = inner as? SACNOutput { return sacn.lastError }
        return nil
    }

    var loopback: LoopbackOutput? { inner as? LoopbackOutput }
}

enum OutputFactory {
    static func make(for show: Show) throws -> RoutingOutput {
        var map: [Int: Int] = [:]
        for entry in show.settings.storm10 where entry.universe >= 1 {
            map[entry.universe] = min(10, max(1, entry.port))
        }
        let mirror = try visualizer(for: show)
        switch show.settings.outputProtocol {
        case .loopback:
            return RoutingOutput(inner: LoopbackOutput(), universeMap: map, mirror: mirror)
        case .artnet:
            let host = show.settings.outputHost.trimmingCharacters(in: .whitespaces)
            guard IPv4.isValid(host) else {
                throw LightError("Art-Net needs an IPv4 address. Leave the protocol on loopback to send nothing.")
            }
            let artnet = try ArtNetOutput(
                host: host,
                port: ArtNet.port,
                universeOffset: show.settings.artNetUniverseOffset
            )
            return RoutingOutput(inner: artnet, universeMap: map, mirror: mirror)
        case .sacn:
            let priority = UInt8(min(200, max(0, show.settings.sacnPriority)))
            if show.settings.sacnMulticast {
                let sacn = try SACNOutput(
                    multicast: true,
                    priority: priority,
                    sourceName: show.settings.sacnSourceName
                )
                return RoutingOutput(inner: sacn, universeMap: map, mirror: mirror)
            }
            let host = show.settings.outputHost.trimmingCharacters(in: .whitespaces)
            guard IPv4.isValid(host) else {
                throw LightError("sACN unicast needs an IPv4 address, or turn multicast on.")
            }
            let sacn = try SACNOutput(
                host: host,
                multicast: false,
                priority: priority,
                sourceName: show.settings.sacnSourceName
            )
            return RoutingOutput(inner: sacn, universeMap: map, mirror: mirror)
        }
    }

    /// Art-Net universe 0 is show universe 1. sACN uses the show universe number. Neither is remapped onto the Storm10.
    private static func visualizer(for show: Show) throws -> DMXOutput? {
        let host = show.settings.visualizerHost.trimmingCharacters(in: .whitespaces)
        switch show.settings.visualizer {
        case .none:
            return nil
        case .artnet:
            guard IPv4.isValid(host) else { throw LightError("The visualizer needs an IPv4 address.") }
            return try ArtNetOutput(host: host, port: ArtNet.port, universeOffset: -1)
        case .sacn:
            guard IPv4.isValid(host) else { throw LightError("The visualizer needs an IPv4 address.") }
            return try SACNOutput(host: host, multicast: false, priority: UInt8(min(200, max(0, show.settings.sacnPriority))), sourceName: show.settings.sacnSourceName)
        }
    }
}
