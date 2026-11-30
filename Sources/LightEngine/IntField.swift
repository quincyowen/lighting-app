import Foundation

public enum IntField {
    public static func parse(_ text: String, min lo: Int, max hi: Int) -> Int? {
        guard lo <= hi else {
            return nil
        }
        
        let trimmedText = text.trimmingCharacters(in: .whitespaces)
        guard let number = Int(trimmedText) else {
            return nil
        }
        
        return number >= lo && number <= hi ? number : nil
    }
}
