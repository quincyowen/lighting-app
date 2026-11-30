import Foundation

public struct ArtNode: Equatable {
    public var ip: String
    public var name: String
    public var lastSeen: Double
    public init(ip: String, name: String, lastSeen: Double) {
        self.ip = ip
        self.name = name
        self.lastSeen = lastSeen
    }
}

public enum NodeList {
    public static func upsert(_ nodes: [ArtNode], ip: String, name: String, at time: Double) -> [ArtNode] {
        var result = nodes
        if let index = result.firstIndex(where: { $0.ip == ip }) {
            result[index].name = name
            result[index].lastSeen = time
        } else {
            result.append(ArtNode(ip: ip, name: name, lastSeen: time))
        }
        return result
    }
    
    public static func pruned(_ nodes: [ArtNode], now: Double, timeout: Double) -> [ArtNode] {
        return nodes.filter { now - $0.lastSeen <= timeout }
    }
    
    public static func sorted(_ nodes: [ArtNode]) -> [ArtNode] {
        return nodes.sorted { node1, node2 in
            let ip1Parts = node1.ip.split(separator: ".").compactMap { Int($0) }
            let ip2Parts = node2.ip.split(separator: ".").compactMap { Int($0) }
            
            if ip1Parts.count == 4 && ip2Parts.count == 4 {
                for i in 0..<4 {
                    if ip1Parts[i] < ip2Parts[i] {
                        return true
                    } else if ip1Parts[i] > ip2Parts[i] {
                        return false
                    }
                }
                // If all parts are equal, sort by name
                return node1.name < node2.name
            } else if ip1Parts.count == 4 {
                return true
            } else if ip2Parts.count == 4 {
                return false
            } else {
                // Both invalid IPs, sort by IP string
                return node1.ip < node2.ip
            }
        }
    }
}