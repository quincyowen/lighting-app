import Foundation

public enum CamelWords {
    public static func words(_ s: String) -> String {
        let chars = Array(s)
        var result = ""
        
        for i in 0..<chars.count {
            if i > 0 {
                let currentChar = chars[i]
                let previousChar = chars[i - 1]
                
                if (currentChar.isUppercase && previousChar.isLowercase) ||
                   (currentChar.isNumber && previousChar.isLetter) ||
                   (currentChar.isLetter && previousChar.isNumber) {
                    result += " "
                }
            }
            result += String(chars[i])
        }
        
        return result.capitalized
    }
}
