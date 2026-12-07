import Foundation

public enum ArtNetPortTypeText {
    public static func text(_ portType: Int) -> String {
        let direction: String
        if (portType & 0x80) != 0 && (portType & 0x40) != 0 {
            direction = "in/out "
        } else if (portType & 0x80) != 0 {
            direction = "out "
        } else if (portType & 0x40) != 0 {
            direction = "in "
        } else {
            direction = ""
        }
        
        let protocolValue = portType & 0x3F
        let protocol: String
        switch protocolValue {
        case 0:
            protocol = "DMX512"
        case 1:
            protocol = "MIDI"
        case 2:
            protocol = "Avab"
        case 3:
            protocol = "CMX"
        case 4:
            protocol = "ADB 62.5"
        case 5:
            protocol = "Art-Net"
        case 6:
            protocol = "DALI"
        default:
            protocol = "protocol \(protocolValue)"
        }
        
        return direction + protocol
    }
}
