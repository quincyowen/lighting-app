import Foundation

/// One MCP session over JSON-RPC: initialize, tools/list, and tools/call.
/// A transport (stdio or Streamable HTTP) turns bytes into `handle(_:)` lines.
public final class MCPServer {
    public static let supportedProtocolVersions = ["2024-11-05", "2025-03-26", "2025-06-18", "2025-11-25"]
    public static let latestProtocolVersion = "2025-11-25"

    /// Echo a supported client version. Anything else gets the newest version this server speaks.
    public static func negotiate(_ requested: String?) -> String {
        guard let requested, supportedProtocolVersions.contains(requested) else { return latestProtocolVersion }
        return requested
    }

    public let name: String
    public let version: String
    public let instructions: String
    public let tools: [MCPToolSpec]

    public init(
        name: String,
        version: String,
        tools: [MCPToolSpec],
        instructions: String = "",
        handler: @escaping (String, [String: Any]) -> MCPToolResult
    ) {
        self.name = name
        self.version = version
        self.tools = tools
        self.instructions = instructions
        self.handler = handler
    }

    private let handler: (String, [String: Any]) -> MCPToolResult

    /// One JSON-RPC message in, one response line out. Nil for a notification (no id).
    public func handle(_ line: String) -> String? {
        guard let data = line.data(using: .utf8) else { return nil }
        switch JSONRPCMessage.parse(data) {
        case .error(let id, let code, let message):
            return JSONRPCMessage.error(id: id, code: code, message: message)
        case .request(let id, let method, let paramsJSON):
            guard let id else { return nil }
            switch objectParams(paramsJSON) {
            case .invalid(let message):
                return JSONRPCMessage.error(id: id, code: -32602, message: message)
            case .object(let params):
                return dispatch(id: id, method: method, params: params)
            }
        }
    }

    private func dispatch(id: JSONRPCMessage.ID, method: String, params: [String: Any]) -> String {
        switch method {
        case "initialize":
            let protocolVersion = Self.negotiate(params["protocolVersion"] as? String)
            var result: [String: Any] = [
                "protocolVersion": protocolVersion,
                "capabilities": ["tools": ["listChanged": false]],
                "serverInfo": ["name": name, "version": version],
            ]
            if !instructions.isEmpty { result["instructions"] = instructions }
            return JSONRPCMessage.result(id: id, resultJSON: MCPArgs.json(result))
        case "ping":
            return JSONRPCMessage.result(id: id, resultJSON: "{}")
        case "tools/list":
            let toolsList = tools.map { tool -> [String: Any] in
                [
                    "name": tool.name,
                    "description": tool.description,
                    "inputSchema": tool.inputSchema(),
                    "annotations": [
                        "readOnlyHint": tool.readOnly,
                        "destructiveHint": !tool.readOnly,
                        "openWorldHint": false,
                    ],
                ]
            }
            return JSONRPCMessage.result(id: id, resultJSON: MCPArgs.json(["tools": toolsList]))
        case "tools/call":
            return callTool(id: id, params: params)
        default:
            return JSONRPCMessage.error(id: id, code: -32601, message: "Method not found: \(method)")
        }
    }

    private func callTool(id: JSONRPCMessage.ID, params: [String: Any]) -> String {
        guard let toolName = params["name"] as? String, !toolName.isEmpty else {
            return JSONRPCMessage.error(id: id, code: -32602, message: "Unknown tool: \(params["name"] as? String ?? "")")
        }
        guard let tool = tools.first(where: { $0.name == toolName }) else {
            return JSONRPCMessage.error(id: id, code: -32602, message: "Unknown tool: \(toolName)")
        }
        let arguments: [String: Any]
        if let raw = params["arguments"] {
            guard let object = raw as? [String: Any] else {
                return JSONRPCMessage.error(id: id, code: -32602, message: "Invalid params: arguments must be an object")
            }
            arguments = object
        } else {
            arguments = [:]
        }
        let outcome: MCPToolResult
        if let message = tool.validate(arguments) {
            outcome = .fail(message)
        } else {
            outcome = handler(toolName, arguments)
        }
        let body: [String: Any] = [
            "content": [["type": "text", "text": outcome.text]],
            "isError": outcome.isError,
        ]
        return JSONRPCMessage.result(id: id, resultJSON: MCPArgs.json(body))
    }

    private enum Params {
        case object([String: Any])
        case invalid(String)
    }

    private func objectParams(_ paramsJSON: String?) -> Params {
        guard let paramsJSON else { return .object([:]) }
        guard let data = paramsJSON.data(using: .utf8),
              let parsed = try? JSONSerialization.jsonObject(with: data) else {
            return .invalid("Invalid params")
        }
        if parsed is [Any] { return .invalid("Invalid params") }
        guard let object = parsed as? [String: Any] else { return .invalid("Invalid params") }
        return .object(object)
    }
}
