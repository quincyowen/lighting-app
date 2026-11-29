import Foundation

public struct SACNSequence {
    public init() {
        // Initializer body required
    }
    
    /// True when a packet with this sequence number from this source should be used.
    public mutating func accept(source: String, sequence: UInt8) -> Bool {
        // Keep a private [String: UInt8] of the last ACCEPTED sequence per source
        if let lastSequence = self.lastSequences[source] {
            // Otherwise diff = Int(Int8(truncatingIfNeeded: Int(sequence) - Int(last)))
            let diff = Int(Int8(truncatingIfNeeded: Int(sequence) - Int(lastSequence)))
            
            // If diff <= 0 && diff > -20, reject: return false and do NOT change the stored value
            if diff <= 0 && diff > -20 {
                return false
            }
        }
        
        // Otherwise accept: store the new sequence and return true
        self.lastSequences[source] = sequence
        return true
    }
    
    /// Forget a source (it timed out or terminated), so its next packet is accepted.
    public mutating func reset(source: String) {
        // reset removes the source's stored value
        self.lastSequences.removeValue(forKey: source)
    }
    
    private var lastSequences: [String: UInt8] = [:]
}