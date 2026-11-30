import Foundation

public enum FeetInchesEntry {
    public static func inches(_ text: String) -> Int? {
        let t = text.replacingOccurrences(of: " ", with: "")
        
        var feet: Int? = nil
        var inch: Int? = nil
        var digits = ""
        
        for ch in t {
            if "0"..."9" ~= ch {
                digits.append(ch)
            } else if ch == "'" {
                if digits.isEmpty || feet != nil || inch != nil {
                    return nil
                }
                feet = Int(digits) ?? 0
                digits = ""
            } else if ch == "\"" {
                if digits.isEmpty || inch != nil {
                    return nil
                }
                inch = Int(digits) ?? 0
                digits = ""
            } else {
                return nil
            }
        }
        
        if !digits.isEmpty || (feet == nil && inch == nil) {
            return nil
        }
        
        return (feet ?? 0) * 12 + (inch ?? 0)
    }
}
