import Foundation

/// Result of one MCP tool call: text for the assistant, and whether the call failed.
public struct MCPToolResult: Equatable {
    public var text: String
    public var isError: Bool

    public init(text: String, isError: Bool = false) {
        self.text = text
        self.isError = isError
    }

    public static func ok(_ text: String) -> MCPToolResult { MCPToolResult(text: text) }
    public static func fail(_ text: String) -> MCPToolResult { MCPToolResult(text: text, isError: true) }
}

/// One MCP tool: name, description and argument fields (checked with ArgSchema).
public struct MCPToolSpec {
    public var name: String
    public var description: String
    public var fields: [ArgSchema.Field]
    /// True when the tool only reads the show. The server publishes this as `readOnlyHint`.
    public var readOnly: Bool

    public init(name: String, description: String, fields: [ArgSchema.Field], readOnly: Bool = false) {
        self.name = name
        self.description = description
        self.fields = fields
        self.readOnly = readOnly
    }

    /// JSON Schema for tools/list. Array fields are arrays of strings unless the field name is "energies" (numbers).
    public func inputSchema() -> [String: Any] {
        var properties: [String: Any] = [:]
        for field in fields {
            var property: [String: Any] = ["type": field.kind.rawValue]
            if let minimum = field.minimum { property["minimum"] = minimum }
            if let maximum = field.maximum { property["maximum"] = maximum }
            if let allowed = field.allowed { property["enum"] = allowed }
            if field.kind == .array { property["items"] = ["type": field.name == "energies" ? "number" : "string"] }
            properties[field.name] = property
        }
        var schema: [String: Any] = ["type": "object", "properties": properties, "additionalProperties": false]
        let required = fields.filter { $0.required }.map { $0.name }
        if !required.isEmpty { schema["required"] = required }
        return schema
    }

    /// ArgSchema errors joined with "; ", or nil when the arguments are valid.
    public func validate(_ args: [String: Any]) -> String? {
        let errors = ArgSchema.validate(args, fields: fields)
        return errors.isEmpty ? nil : errors.joined(separator: "; ")
    }
}

/// Typed readers for MCP arguments. JSON numbers can arrive as Int or Double.
public enum MCPArgs {
    public static func number(_ args: [String: Any], _ key: String) -> Double? {
        if let value = args[key] as? Int { return Double(value) }
        if let value = args[key] as? Double { return value }
        return nil
    }

    public static func string(_ args: [String: Any], _ key: String) -> String? {
        args[key] as? String
    }

    /// String items of an array argument; other items are skipped. [] when missing.
    public static func strings(_ args: [String: Any], _ key: String) -> [String] {
        (args[key] as? [Any] ?? []).compactMap { $0 as? String }
    }

    /// Number items of an array argument; other items are skipped. [] when missing.
    public static func numbers(_ args: [String: Any], _ key: String) -> [Double] {
        var out: [Double] = []
        for item in args[key] as? [Any] ?? [] {
            if let value = item as? Int { out.append(Double(value)) } else if let value = item as? Double { out.append(value) }
        }
        return out
    }

    /// Compact JSON text (sorted keys, unescaped slashes) for a tool result; "{}" if it cannot be encoded.
    public static func json(_ object: Any) -> String {
        guard JSONSerialization.isValidJSONObject(object),
              let data = try? JSONSerialization.data(withJSONObject: object, options: [.sortedKeys, .withoutEscapingSlashes]),
              let text = String(data: data, encoding: .utf8) else { return "{}" }
        return text
    }
}
