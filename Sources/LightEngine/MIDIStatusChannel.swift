import Foundation

public enum MIDIStatusChannel {
    public static func channel(_ status: Int) -> Int? {
        if status < 0x80 || status > 0xEF {
            return nil
        }
        return (status & 0x0F) + 1
    }
}
