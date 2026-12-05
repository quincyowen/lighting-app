import Foundation

public final class MCPServer {
    public let name: String
    public let version: String
    public let tools: [MCPToolSpec]
    public init(name: String, version: String, tools: [MCPToolSpec], handler: @escaping (String, [String: Any]) -> MCPToolResult)
    {
        self.name = name
        self.version = version
        self.tools = tools
        self.handler = handler
    }
    
    private let handler: (String, [String: Any]) -> MCPToolResult
    
    /// One JSON-RPC message in, one response line out; nil for a notification (no id).
    public func handle(_ line: String) -> String? {
        guard let data = line.data(using: .utf8) else {
            return nil
        }
        
        let parsed = JSONRPCMessage.parse(data)
        
        switch parsed {
        case .error(let id, let code, let message):
            return JSONRPCMessage.error(id: id, code: code, message: message)
            
        case .request(let id, let method, let paramsJSON):
            // Return nil for notifications (no id)
            guard let id = id else { return nil }
            
            // Parse params
            let params: [String: Any] = {
                guard let paramsJSON = paramsJSON else { return [:] }
                do {
                    if let paramsData = paramsJSON.data(using: .utf8),
                       let parsed = try JSONSerialization.jsonObject(with: paramsData, options: []) as? [String: Any] {
                        return parsed
                    }
                } catch {
                    // Return empty params on parse error
                }
                return [:]
            }()
            
            switch method {
            case "initialize":
                let protocolVersion = params["protocolVersion"] as? String ?? "2025-06-18"
                let capabilities: [String: Any] = ["tools": [:]]
                let serverInfo: [String: Any] = [
                    "name": name,
                    "version": version
                ]
                let result: [String: Any] = [
                    "protocolVersion": protocolVersion,
                    "capabilities": capabilities,
                    "serverInfo": serverInfo
                ]
                return JSONRPCMessage.result(id: id, resultJSON: MCPArgs.json(result))
                
            case "ping":
                return JSONRPCMessage.result(id: id, resultJSON: "{}")
                
            case "tools/list":
                let toolsList = tools.map { tool in
                    [
                        "name": tool.name,
                        "description": tool.description,
                        "inputSchema": tool.inputSchema()
                    ]
                }
                let result: [String: Any] = ["tools": toolsList]
                return JSONRPCMessage.result(id: id, resultJSON: MCPArgs.json(result))
                
            case "tools/call":
                let toolName = params["name"] as? String
                guard let toolName = toolName else {
                    return JSONRPCMessage.error(id: id, code: -32602, message: "Unknown tool: \(toolName ?? "")")
                }
                
                // Find the tool
                guard let tool = tools.first(where: { $0.name == toolName }) else {
                    return JSONRPCMessage.error(id: id, code: -32602, message: "Unknown tool: \(toolName)")
                }
                
                // Call the handler
                let arguments = params["arguments"] as? [String: Any] ?? [:]
                let result = handler(toolName, arguments)
                
                let content: [[String: Any]] = [
                    [
                        "type": "text",
                        "text": result.text
                    ]
                ]
                let finalResult: [String: Any] = [
                    "content": content,
                    "isError": result.isError
                ]
                return JSONRPCMessage.result(id: id, resultJSON: MCPArgs.json(finalResult))
                
            default:
                return JSONRPCMessage.error(id: id, code: -32601, message: "Method not found: \(method)")
            }
        }
    }
}