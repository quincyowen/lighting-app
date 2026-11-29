import XCTest
@testable import LightEngine

final class JSONRPCMessageTests: XCTestCase {
    private func p(_ s: String) -> JSONRPCMessage.Parsed { JSONRPCMessage.parse(Data(s.utf8)) }

    func testParse() {
        XCTAssertEqual(p(#"{"jsonrpc":"2.0","id":7,"method":"tools/call","params":{"name":"a/b","cue":3}}"#),
                       .request(id: .number(7), method: "tools/call", paramsJSON: #"{"cue":3,"name":"a/b"}"#))
        XCTAssertEqual(p(#"{"jsonrpc":"2.0","id":"x1","method":"ping"}"#), .request(id: .string("x1"), method: "ping", paramsJSON: nil))
        XCTAssertEqual(p(#"{"jsonrpc":"2.0","method":"notifications/initialized","params":[1]}"#),
                       .request(id: nil, method: "notifications/initialized", paramsJSON: "[1]"))
    }

    func testErrors() {
        XCTAssertEqual(p("{nope"), .error(id: nil, code: -32700, message: "Parse error"))
        XCTAssertEqual(p(#"{"jsonrpc":"1.0","id":2,"method":"x"}"#), .error(id: .number(2), code: -32600, message: "Invalid Request"))
        XCTAssertEqual(p(#"{"jsonrpc":"2.0","id":"a"}"#), .error(id: .string("a"), code: -32600, message: "Invalid Request"))
        XCTAssertEqual(p("[1,2]"), .error(id: nil, code: -32600, message: "Invalid Request"))
        XCTAssertEqual(p(#"{"jsonrpc":"2.0","id":3,"method":"x","params":5}"#), .error(id: .number(3), code: -32602, message: "Invalid params"))
    }

    func testResponses() {
        XCTAssertEqual(JSONRPCMessage.result(id: .number(1), resultJSON: "{}"), #"{"jsonrpc":"2.0","id":1,"result":{}}"#)
        XCTAssertEqual(JSONRPCMessage.error(id: .string("q\"1"), code: -32601, message: "Method not found"),
                       #"{"jsonrpc":"2.0","id":"q\"1","error":{"code":-32601,"message":"Method not found"}}"#)
        XCTAssertEqual(JSONRPCMessage.error(id: nil, code: -32700, message: "Parse error"),
                       #"{"jsonrpc":"2.0","id":null,"error":{"code":-32700,"message":"Parse error"}}"#)
    }
}
