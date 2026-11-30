import Foundation

public enum OSCAddressCheck {
    public static func isValid(_ address: String) -> Bool {
        // Check if the address starts with "/" and is at least 2 characters long
        guard address.hasPrefix("/") && address.count >= 2 else {
            return false
        }
        
        // Check if the address contains "//" or ends with "/"
        guard !address.contains("//") && !address.hasSuffix("/") else {
            return false
        }
        
        // Check if every character is printable ASCII 0x21...0x7E
        let printableASCII = CharacterSet(charactersIn: "!")
        let nonPrintableASCII = CharacterSet(charactersIn: String(UnicodeScalar(0x21)...UnicodeScalar(0x7E)))
        guard address.unicodeScalars.allSatisfy({ nonPrintableASCII.contains($0) }) else {
            return false
        }
        
        // Check if the address contains any of these characters: # * , ? [ ] { }
        let invalidCharacters: Set<Character> = ["#", "*", ",", "?", "[", "]", "{", "}"]
        guard address.allSatisfy({ !invalidCharacters.contains($0) }) else {
            return false
        }
        
        return true
    }
}
