import Foundation
import LightEngine

/// Remaps show universes onto node ports before the protocol encoder runs.
/// An ENTTEC Storm10 port is 1-based. Art-Net then applies the show offset
/// (default -1, so port 1 is Art-Net port-address 0). sACN uses the port number
/// as the universe.
final class RoutingOutput: DMXOutput {
    let inner: DMXOutput
    var universeMap: [Int: Int]

    init(inner: DMXOutput, universeMap: [Int: Int]) {
        self.inner = inner
        self.universeMap = universeMap
    }

    func send(universes: [Int: [UInt8]], at time: Double) {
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
        switch show.settings.outputProtocol {
        case .loopback:
            return RoutingOutput(inner: LoopbackOutput(), universeMap: map)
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
            return RoutingOutput(inner: artnet, universeMap: map)
        case .sacn:
            let priority = UInt8(min(200, max(0, show.settings.sacnPriority)))
            if show.settings.sacnMulticast {
                let sacn = try SACNOutput(
                    multicast: true,
                    priority: priority,
                    sourceName: show.settings.sacnSourceName
                )
                return RoutingOutput(inner: sacn, universeMap: map)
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
            return RoutingOutput(inner: sacn, universeMap: map)
        }
    }
}
