import Foundation

public struct HostPort: Equatable {
    public var host: String
    public var port: Int
    public init(host: String, port: Int) {
        self.host = host
        self.port = port
    }
}

public enum HostPortParse {
    public static func parse(_ text: String, defaultPort: Int) -> HostPort? {
        let t = text.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty else { return nil }
        
        let chars = Array(t)
        
        if chars[0] == "[" {
            guard let j = chars.firstIndex(of: "]") else { return nil }
            let host = String(chars[1..<j])
            guard !host.isEmpty else { return nil }
            
            if j == chars.count - 1 {
                return HostPort(host: host, port: defaultPort)
            } else if chars[j + 1] == ":" {
                let portStr = String(chars[(j + 2)...])
                guard let port = Int(portStr), port >= 1, port <= 65535 else { return nil }
                return HostPort(host: host, port: port)
            } else {
                return nil
            }
        } else {
            let colonCount = t.filter { $0 == ":" }.count
            
            if colonCount == 0 {
                return HostPort(host: t, port: defaultPort)
            } else if colonCount == 1 {
                let parts = t.split(separator: ":")
                guard parts.count == 2 else { return nil }
                let host = String(parts[0])
                guard !host.contains(" ") else { return nil }
                guard let port = Int(parts[1]), port >= 1, port <= 65535 else { return nil }
                return HostPort(host: host, port: port)
            } else {
                return HostPort(host: t, port: defaultPort)
            }
        }
    }
}
