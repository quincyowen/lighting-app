import XCTest
@testable import LightEngine

final class MCPServerTests: XCTestCase {
    private func server() -> MCPServer {
        let spec = MCPToolSpec(name: "echo", description: "Echo", fields: [ArgSchema.Field(name: "text", kind: .string, required: true)])
        return MCPServer(name: "lighting", version: "0.1", tools: [spec]) { name, args in
            let text = args["text"] as? String ?? ""
            return text.isEmpty ? .fail("empty") : .ok("\(name): \(text)")
        }
    }

    func testInitializeListAndNotifications() {
        let s = server()
        let initReply = MCPRig.object(s.handle(#"{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26"}}"#)!)
        let result = initReply["result"] as? [String: Any] ?? [:]
        XCTAssertEqual(result["protocolVersion"] as? String, "2025-03-26")
        let current = MCPRig.object(s.handle(#"{"jsonrpc":"2.0","id":7,"method":"initialize","params":{"protocolVersion":"2025-11-25"}}"#)!)
        XCTAssertEqual((current["result"] as? [String: Any])?["protocolVersion"] as? String, "2025-11-25")
        XCTAssertEqual((result["serverInfo"] as? [String: Any])?["name"] as? String, "lighting")
        XCTAssertNotNil((result["capabilities"] as? [String: Any])?["tools"])
        XCTAssertNil(s.handle(#"{"jsonrpc":"2.0","method":"notifications/initialized"}"#))
        XCTAssertEqual(s.handle(#"{"jsonrpc":"2.0","id":"p","method":"ping"}"#), #"{"jsonrpc":"2.0","id":"p","result":{}}"#)
        let list = MCPRig.object(s.handle(#"{"jsonrpc":"2.0","id":2,"method":"tools/list"}"#)!)
        let tools = (list["result"] as? [String: Any])?["tools"] as? [[String: Any]] ?? []
        XCTAssertEqual(tools.map { $0["name"] as? String }, ["echo"])
        XCTAssertEqual((tools.first?["inputSchema"] as? [String: Any])?["required"] as? [String], ["text"])
    }

    func testCallsAndErrors() {
        let s = server()
        let ok = MCPRig.object(s.handle(#"{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"echo","arguments":{"text":"hi"}}}"#)!)
        let okResult = ok["result"] as? [String: Any] ?? [:]
        XCTAssertEqual((okResult["content"] as? [[String: Any]])?.first?["text"] as? String, "echo: hi")
        XCTAssertEqual(okResult["isError"] as? Bool, false)
        let bad = MCPRig.object(s.handle(#"{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"echo"}}"#)!)
        XCTAssertEqual((bad["result"] as? [String: Any])?["isError"] as? Bool, true)
        let unknown = MCPRig.object(s.handle(#"{"jsonrpc":"2.0","id":5,"method":"tools/call","params":{"name":"nope"}}"#)!)
        XCTAssertEqual((unknown["error"] as? [String: Any])?["code"] as? Int, -32602)
        XCTAssertEqual((unknown["error"] as? [String: Any])?["message"] as? String, "Unknown tool: nope")
        let missing = MCPRig.object(s.handle(#"{"jsonrpc":"2.0","id":6,"method":"resources/list"}"#)!)
        XCTAssertEqual((missing["error"] as? [String: Any])?["code"] as? Int, -32601)
        let garbage = MCPRig.object(s.handle("not json")!)
        XCTAssertEqual((garbage["error"] as? [String: Any])?["code"] as? Int, -32700)
        let batch = MCPRig.object(s.handle(#"[{"jsonrpc":"2.0","id":1,"method":"ping"}]"#)!)
        XCTAssertEqual((batch["error"] as? [String: Any])?["code"] as? Int, -32600)
    }
}
