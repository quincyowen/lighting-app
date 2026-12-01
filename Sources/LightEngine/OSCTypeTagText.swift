import Foundation

public enum OSCTypeTagText {
    public static func text(_ tags: String) -> String? {
        guard tags.hasPrefix(",") else {
            return nil
        }
        
        let tagMap: [Character: String] = [
            "i": "int",
            "f": "float",
            "s": "string",
            "b": "blob",
            "T": "true",
            "F": "false",
            "N": "nil",
            "h": "int64",
            "d": "double",
            "t": "timetag"
        ]
        
        var result: [String] = []
        for char in tags.dropFirst() {
            if let text = tagMap[char] {
                result.append(text)
            } else {
                result.append("?")
            }
        }
        
        return result.joined(separator: ", ")
    }
}
