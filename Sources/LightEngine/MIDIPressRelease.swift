import Foundation

public enum MIDIPressRelease {
    public static func isPress(status: Int, data2: Int) -> Bool? {
        let kind = status & 0xF0
        
        switch kind {
        case 0x90: // note on
            return data2 > 0
        case 0x80: // note off
            return false
        case 0xB0: // control change
            return data2 >= 64
        default:
            return nil
        }
    }
}
