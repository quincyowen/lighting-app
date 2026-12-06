import Foundation

public enum MCPUnknownKeys {
    public static func unknown(_ args: [String: Any], allowed: [String]) -> [String] {
        return args.keys.filter { !allowed.contains($0) }.sorted()
    }

    public static func message(tool: String, unknown: [String], allowed: [String]) -> String? {
        guard !unknown.isEmpty else { return nil }
        
        let unknownString = unknown.joined(separator: ", ")
        let allowedString = allowed.isEmpty ? "none" : allowed.sorted().joined(separator: ", ")
        
        return "\(tool): unknown argument\(unknown.count == 1 ? "" : "s") \(unknownString). Allowed: \(allowedString)"
    }
}
