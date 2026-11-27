import Foundation

public enum LiveTriggerAction: Equatable {
    case cueOn(Int)
    case cueOff(Int)
    case page(Int)
    case transport(Int)
}

public enum LiveTriggerMIDI {
    public static func decode(_ bytes: [UInt8]) -> LiveTriggerAction? {
        // Handle page change messages (Program Change)
        if bytes.count >= 2, bytes[0] == 0xCF {
            let p = Int(bytes[1])
            return p <= 10 ? .page(p) : nil
        }
        
        // All other messages must be 3 bytes long
        guard bytes.count == 3 else {
            return nil
        }
        
        let d1 = Int(bytes[1])
        let d2 = Int(bytes[2])
        
        switch bytes[0] {
        case 0x9F:
            return d2 > 0 ? .cueOn(d1) : .cueOff(d1)
        case 0x8F:
            return .cueOff(d1)
        case 0xBF:
            return (d1 == 1 && d2 >= 1 && d2 <= 5) ? .transport(d2) : nil
        default:
            return nil
        }
    }
    
    public static func cueIndex(page: Int, note: Int) -> Int {
        return (page - 1) * 128 + note
    }
}