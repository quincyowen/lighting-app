import Foundation

public enum JSONRPCMessage {
    public enum ID: Equatable {
        case number(Int)
        case string(String)
    }
    public enum Parsed: Equatable {
        /// id is nil for a notification. paramsJSON is nil when there are no params.
        case request(id: ID?, method: String, paramsJSON: String?)
        case error(id: ID?, code: Int, message: String)
    }
    
    public static func parse(_ data: Data) -> Parsed {
        do {
            guard let jsonObject = try JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]) as? [String: Any] else {
                return .error(id: nil, code: -32600, message: "Invalid Request")
            }
            
            // Check jsonrpc version
            guard jsonObject["jsonrpc"] as? String == "2.0" else {
                let id = extractID(from: jsonObject)
                return .error(id: id, code: -32600, message: "Invalid Request")
            }
            
            // Check method
            guard let method = jsonObject["method"] as? String else {
                let id = extractID(from: jsonObject)
                return .error(id: id, code: -32600, message: "Invalid Request")
            }
            
            // Extract id
            let id = extractID(from: jsonObject)
            
            // Handle params
            if let params = jsonObject["params"] {
                if !(params is [String: Any] || params is [Any]) {
                    return .error(id: id, code: -32602, message: "Invalid params")
                }
                
                // Serialize params back to JSON string
                let paramsData = try JSONSerialization.data(withJSONObject: params, options: [.sortedKeys, .withoutEscapingSlashes])
                let paramsJSON = String(data: paramsData, encoding: .utf8)
                
                return .request(id: id, method: method, paramsJSON: paramsJSON)
            } else {
                return .request(id: id, method: method, paramsJSON: nil)
            }
        } catch {
            return .error(id: nil, code: -32700, message: "Parse error")
        }
    }
    
    public static func result(id: ID?, resultJSON: String) -> String {
        let idString = renderID(id: id)
        return "{\"jsonrpc\":\"2.0\",\"id\":\(idString),\"result\":\(resultJSON)}"
    }
    
    public static func error(id: ID?, code: Int, message: String) -> String {
        let idString = renderID(id: id)
        // For the message string, we need to properly encode it for JSON
        let messageJSON = jsonString(message)
        return "{\"jsonrpc\":\"2.0\",\"id\":\(idString),\"error\":{\"code\":\(code),\"message\":\(messageJSON)}}"
    }
    
    private static func jsonString(_ s: String) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.withoutEscapingSlashes]
        guard let data = try? encoder.encode(s), let text = String(data: data, encoding: .utf8) else { return "\"\"" }
        return text
    }

    private static func extractID(from jsonObject: [String: Any]) -> ID? {
        if let idString = jsonObject["id"] as? String {
            return .string(idString)
        } else if let idNumber = jsonObject["id"] as? Int {
            return .number(idNumber)
        }
        return nil
    }
    
    private static func renderID(id: ID?) -> String {
        switch id {
        case .number(let n):
            return "\(n)"
        case .string(let s):
            // Properly encode the string for JSON using JSONSerialization directly 
            return jsonString(s)
        case nil:
            return "null"
        }
    }
}