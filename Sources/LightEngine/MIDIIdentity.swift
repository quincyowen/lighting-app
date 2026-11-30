import Foundation

public struct IdentityReply: Equatable {
    public var device: Int
    public var manufacturer: [UInt8]
    public var family: Int
    public var model: Int
    public var version: [UInt8]
    public init(device: Int, manufacturer: [UInt8], family: Int, model: Int, version: [UInt8]) {
        self.device = device
        self.manufacturer = manufacturer
        self.family = family
        self.model = model
        self.version = version
    }
}

public enum MIDIIdentity {
    public static func request(device: Int) -> [UInt8] {
        return [0xF0, 0x7E, UInt8(device & 0x7F), 0x06, 0x01, 0xF7]
    }
    
    public static func parse(_ bytes: [UInt8]) -> IdentityReply? {
        // Check if the bytes match the expected structure
        guard bytes.count >= 6 else { return nil }
        guard bytes[0] == 0xF0 else { return nil }
        guard bytes.last == 0xF7 else { return nil }
        guard bytes[1] == 0x7E else { return nil }
        guard bytes[3] == 0x06 else { return nil }
        guard bytes[4] == 0x02 else { return nil }
        
        // Check that all bytes between start and end are < 0x80
        for i in 1..<(bytes.count - 1) {
            if bytes[i] >= 0x80 { return nil }
        }
        
        let device = Int(bytes[2])
        
        // Determine manufacturer length (1 or 3 bytes)
        let manufacturerStartIndex = 5
        let manufacturerLength = bytes[manufacturerStartIndex] == 0x00 ? 3 : 1
        
        // Calculate expected total length:
        // 1 byte for F0 + 1 byte for 0x7E + 1 byte for device + 1 byte for 0x06 + 1 byte for 0x02 + 
        // manufacturerLength bytes + 2 bytes for family + 2 bytes for model + 4 bytes for version + 1 byte for 0xF7
        let expectedLength = 1 + 1 + 1 + 1 + 1 + manufacturerLength + 2 + 2 + 4 + 1
        let totalLength = bytes.count
        
        if totalLength != expectedLength {
            return nil
        }
        
        // Extract manufacturer
        let manufacturer = Array(bytes[manufacturerStartIndex..<(manufacturerStartIndex + manufacturerLength)])
        
        // Extract family (2 bytes, LSB first)
        let familyLsb = Int(bytes[manufacturerStartIndex + manufacturerLength])
        let familyMsb = Int(bytes[manufacturerStartIndex + manufacturerLength + 1])
        let family = familyLsb | (familyMsb << 7)
        
        // Extract model (2 bytes, LSB first)
        let modelLsb = Int(bytes[manufacturerStartIndex + manufacturerLength + 2])
        let modelMsb = Int(bytes[manufacturerStartIndex + manufacturerLength + 3])
        let model = modelLsb | (modelMsb << 7)
        
        // Extract version (4 bytes)
        let version = [
            bytes[manufacturerStartIndex + manufacturerLength + 4],
            bytes[manufacturerStartIndex + manufacturerLength + 5],
            bytes[manufacturerStartIndex + manufacturerLength + 6],
            bytes[manufacturerStartIndex + manufacturerLength + 7]
        ]
        
        return IdentityReply(device: device, manufacturer: manufacturer, family: family, model: model, version: version)
    }
    
    public static func manufacturerText(_ id: [UInt8]) -> String {
        return id.map { String(format: "%02X", $0) }.joined(separator: " ")
    }
}