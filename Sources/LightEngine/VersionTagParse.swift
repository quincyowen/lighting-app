import Foundation

public enum VersionTagParse {
    public static func parse(_ s: String) -> Int? {
        let trimmed = s.trimmingCharacters(in: .whitespaces)
        let chars = Array(trimmed)
        
        if chars.isEmpty {
            return nil
        }
        
        var startIndex = 0
        if chars[0] == "v" || chars[0] == "V" {
            startIndex = 1
        }
        
        if chars.count - startIndex > 6 {
            return nil
        }
        
        var numberString = ""
        for i in startIndex..<chars.count {
            if chars[i].isASCII && chars[i].isNumber {
                numberString.append(chars[i])
            } else {
                return nil
            }
        }
        
        return Int(numberString)
    }
}
