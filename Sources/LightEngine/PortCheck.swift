import Foundation

public enum PortCheck {
    public struct Issue: Equatable {
        public let port: Int
        public let names: [String]
        public let reason: String
        public init(port: Int, names: [String], reason: String) {
            self.port = port
            self.names = names
            self.reason = reason
        }
    }
    /// ports maps an input name (e.g. "OSC in", "Art-Net") to its listening port.
    public static func issues(_ ports: [String: Int]) -> [Issue] {
        var issues: [Issue] = []
        
        // Check for invalid ports (outside 1...65535)
        for (name, port) in ports {
            if port < 1 || port > 65535 {
                issues.append(Issue(port: port, names: [name], reason: "invalid"))
            }
        }
        
        // Check for conflicts (valid ports used by two or more names)
        var portToNames: [Int: [String]] = [:]
        for (name, port) in ports {
            if port >= 1 && port <= 65535 {
                portToNames[port, default: []].append(name)
            }
        }
        
        for (port, names) in portToNames {
            if names.count >= 2 {
                issues.append(Issue(port: port, names: names.sorted(), reason: "conflict"))
            }
        }
        
        // Sort issues by port ascending, then reason, then first name
        issues.sort { issue1, issue2 in
            if issue1.port != issue2.port {
                return issue1.port < issue2.port
            }
            if issue1.reason != issue2.reason {
                return issue1.reason < issue2.reason
            }
            return issue1.names.first! < issue2.names.first!
        }
        
        return issues
    }
}