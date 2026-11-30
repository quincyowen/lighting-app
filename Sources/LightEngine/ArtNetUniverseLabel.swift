import Foundation

public enum ArtNetUniverseLabel {
    /// universe is the app's number; oneBased means app universe 1 is Art-Net port-address 0.
    public static func label(universe: Int, oneBased: Bool) -> String? {
        let port = oneBased ? universe - 1 : universe
        guard 0 <= port && port <= 32767 else {
            return nil
        }
        
        let net = port >> 8
        let sub = (port >> 4) & 15
        let uni = port & 15
        return "\(net):\(sub):\(uni)"
    }
    
    public static func parse(_ text: String, oneBased: Bool) -> Int? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        
        // Try parsing as a plain integer first
        if let number = Int(trimmed) {
            let minVal = oneBased ? 1 : 0
            let maxVal = oneBased ? 32768 : 32767
            guard minVal <= number && number <= maxVal else {
                return nil
            }
            return number
        }
        
        // Try parsing as Net:SubNet:Universe format
        let parts = trimmed.components(separatedBy: CharacterSet(charactersIn: ":."))
        guard parts.count == 3,
              let net = Int(parts[0]),
              let sub = Int(parts[1]),
              let uni = Int(parts[2]),
              0 <= net && net <= 127,
              0 <= sub && sub <= 15,
              0 <= uni && uni <= 15 else {
            return nil
        }
        
        let port = (net << 8) | (sub << 4) | uni
        return oneBased ? port + 1 : port
    }
}