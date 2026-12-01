import Foundation

public enum RunningStatusEncoder {
    public static func encode(_ messages: [[UInt8]]) -> [UInt8] {
        var result: [UInt8] = []
        var runningStatus: UInt8? = nil
        
        for message in messages {
            // Skip empty messages
            guard !message.isEmpty else { continue }
            
            let firstByte = message[0]
            
            // If first byte is < 0x80, skip the message
            if firstByte < 0x80 {
                continue
            }
            
            // System exclusive / system common messages (0xF0...0xF7)
            if (0xF0...0xF7).contains(firstByte) {
                result.append(contentsOf: message)
                runningStatus = nil
            }
            // Realtime messages (0xF8...0xFF)
            else if (0xF8...0xFF).contains(firstByte) {
                result.append(contentsOf: message)
                // Running status unchanged
            }
            // Channel messages (0x80...0xEF)
            else if (0x80...0xEF).contains(firstByte) {
                if let status = runningStatus, status == firstByte {
                    // Same as running status, append only the data bytes
                    result.append(contentsOf: message.dropFirst())
                } else {
                    // Different from running status, append whole message
                    result.append(contentsOf: message)
                    runningStatus = firstByte
                }
            }
        }
        
        return result
    }
}