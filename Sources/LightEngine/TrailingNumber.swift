import Foundation

public enum TrailingNumber {
    public static func number(_ s: String) -> Int? {
        let trimmed = s.trimmingCharacters(in: .whitespaces)
        let chars = Array(trimmed)
        
        var digitCount = 0
        for ch in chars.reversed() {
            if ch.isASCII && ch.isNumber {
                digitCount += 1
            } else {
                break
            }
        }
        
        if digitCount == 0 || digitCount > 9 {
            return nil
        }
        
        let startIndex = chars.count - digitCount
        let endIndex = chars.count
        let numberString = String(chars[startIndex..<endIndex])
        
        return Int(numberString)
    }
}
