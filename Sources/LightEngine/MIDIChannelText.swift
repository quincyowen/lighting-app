import Foundation

public enum MIDIChannelText {
    public static func text(_ channel: Int) -> String {
        if channel == 0 {
            return "Omni"
        } else if (1...16).contains(channel) {
            return "Ch \(channel)"
        } else {
            return "Invalid"
        }
    }

    public static func parse(_ text: String) -> Int? {
        let trimmedText = text.trimmingCharacters(in: .whitespaces).lowercased()
        
        if trimmedText == "omni" {
            return 0
        } else if trimmedText.hasPrefix("ch") {
            let channelText = trimmedText.dropFirst(2).trimmingCharacters(in: .whitespaces)
            if let channelNumber = Int(channelText), (1...16).contains(channelNumber) {
                return channelNumber
            }
        }
        
        return nil
    }
}
