import Foundation

public struct BankProgram {
    private var msb: [Int] = Array(repeating: 0, count: 16) // MSB per channel (0-15)
    private var lsb: [Int] = Array(repeating: 0, count: 16) // LSB per channel (0-15)
    
    public init() {}
    
    /// Feed one complete channel message. Returns [channel, bank, program] for a Program Change, otherwise nil.
    public mutating func feed(_ message: [UInt8]) -> [Int]? {
        // Empty message → nil
        guard !message.isEmpty else { return nil }
        
        let status = message[0]
        let channel = Int(status & 0x0F)
        
        // Controller message (0xB0)
        if (status & 0xF0) == 0xB0, message.count >= 3 {
            if message[1] == 0 {
                // Bank Select MSB
                msb[channel] = Int(message[2] & 0x7F)
            } else if message[1] == 32 {
                // Bank Select LSB
                lsb[channel] = Int(message[2] & 0x7F)
            }
            // Return nil for other controllers
            return nil
        }
        
        // Program Change message (0xC0)
        if (status & 0xF0) == 0xC0, message.count >= 2 {
            let program = Int(message[1] & 0x7F)
            let bank = msb[channel] * 128 + lsb[channel]
            return [channel, bank, program]
        }
        
        // Anything else → nil
        return nil
    }
}