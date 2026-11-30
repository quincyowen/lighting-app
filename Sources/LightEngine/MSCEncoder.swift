import Foundation

public enum MSCEncoder {
    public static func message(device: Int, command: String, cue: String?, list: String?) -> [UInt8]? {
        // Validate device
        guard device >= 0 && device <= 127 else {
            return nil
        }
        
        // Normalize command
        let normalizedCommand = command.trimmingCharacters(in: .whitespaces).lowercased()
        
        // Map command to byte value
        let commandByte: UInt8?
        switch normalizedCommand {
        case "go":
            commandByte = 0x01
        case "stop":
            commandByte = 0x02
        case "resume":
            commandByte = 0x03
        case "reset":
            commandByte = 0x0A
        case "go_off":
            commandByte = 0x0B
        default:
            return nil
        }
        
        // Validate cue and list
        let cueString = cue?.trimmingCharacters(in: .whitespaces)
        let listString = list?.trimmingCharacters(in: .whitespaces)
        
        // If list is provided but cue is nil, return nil
        if listString != nil && cueString == nil {
            return nil
        }
        
        // Validate cue and list content (only digits and "." allowed)
        if let cue = cueString, !cue.isEmpty {
            let validCueChars = CharacterSet.decimalDigits.union(CharacterSet(charactersIn: "."))
            if !cue.unicodeScalars.allSatisfy({ validCueChars.contains($0) }) {
                return nil
            }
        }
        
        if let list = listString, !list.isEmpty {
            let validListChars = CharacterSet.decimalDigits.union(CharacterSet(charactersIn: "."))
            if !list.unicodeScalars.allSatisfy({ validListChars.contains($0) }) {
                return nil
            }
        }
        
        // Build the message
        var result: [UInt8] = [0xF0, 0x7F, UInt8(device), 0x02, 0x01, commandByte!]
        
        // Add cue if present
        if let cue = cueString, !cue.isEmpty {
            for char in cue.unicodeScalars {
                result.append(UInt8(char.value))
            }
        }
        
        // Add list if present
        if let list = listString, !list.isEmpty {
            result.append(0x00) // Separator byte
            for char in list.unicodeScalars {
                result.append(UInt8(char.value))
            }
        }
        
        result.append(0xF7) // End byte
        
        return result
    }
}