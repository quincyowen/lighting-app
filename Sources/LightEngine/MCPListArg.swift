import Foundation

public enum MCPListArg {
    public static func parse(_ value: Any?) -> [String]? {
        guard let value = value else {
            return nil
        }
        
        if let stringArray = value as? [String] {
            return stringArray.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        } else if let anyArray = value as? [Any] {
            var stringArray: [String] = []
            for item in anyArray {
                guard let str = item as? String else {
                    return nil
                }
                stringArray.append(str.trimmingCharacters(in: .whitespaces))
            }
            return stringArray.filter { !$0.isEmpty }
        } else if let stringValue = value as? String {
            return stringValue.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        } else {
            return nil
        }
    }
}
