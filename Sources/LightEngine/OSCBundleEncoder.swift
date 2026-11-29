import Foundation

public enum OSCBundleEncoder {
    /// timeTag 1 means \"immediately\".
    public static func encode(_ messages: [OSCMessage], timeTag: UInt64 = 1) -> Data {
        // Create the header with "#bundle" followed by a null byte
        let header = "#bundle".data(using: .ascii)! + Data([0])
        
        // Convert timeTag to big-endian 8 bytes
        var timeTagBytes = timeTag.bigEndian
        let timeTagData = Data(bytes: &timeTagBytes, count: MemoryLayout<UInt64>.size)
        
        // Combine header and timeTag
        var result = header + timeTagData
        
        // Process each message
        for message in messages {
            let encodedMessage = OSC.encode(message)
            let length = UInt32(encodedMessage.count)
            
            // Convert message length to big-endian 4 bytes
            var lengthBytes = length.bigEndian
            let lengthData = Data(bytes: &lengthBytes, count: MemoryLayout<UInt32>.size)
            
            // Append length and message data
            result += lengthData + encodedMessage
        }
        
        return result
    }
}