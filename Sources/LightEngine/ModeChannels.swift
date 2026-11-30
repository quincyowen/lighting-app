import Foundation

public enum ModeChannels {
    public static func count(_ modeName: String) -> Int? {
        let chars = Array(modeName.lowercased())
        
        for i in 0..<(chars.count - 1) {
            if chars[i] == "c" && chars[i + 1] == "h" {
                var j = i - 1
                if j >= 0 && (chars[j] == " " || chars[j] == "-") {
                    j -= 1
                }
                
                var digits: [Character] = []
                while j >= 0 && chars[j].isNumber {
                    digits.insert(chars[j], at: 0)
                    j -= 1
                }
                
                if !digits.isEmpty {
                    return Int(String(digits))
                }
            }
        }
        
        return nil
    }
}
