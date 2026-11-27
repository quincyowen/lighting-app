import Foundation

public enum MSCCommand: UInt8, Equatable {
    case go = 0x01, stop = 0x02, resume = 0x03, load = 0x05, set = 0x06, fire = 0x07, allOff = 0x08, restore = 0x09, reset = 0x0A, goOff = 0x0B
}

public struct MSCMessage: Equatable {
    public var deviceID: UInt8
    public var format: UInt8
    public var command: MSCCommand
    public var cue: String?
    public var list: String?
    public init(deviceID: UInt8, format: UInt8, command: MSCCommand, cue: String?, list: String?) { self.deviceID = deviceID; self.format = format; self.command = command; self.cue = cue; self.list = list }
}

public enum MSCParser {
    public static func parse(_ bytes: [UInt8]) -> MSCMessage? {
        // Check if the message meets all requirements
        guard bytes.count >= 7 &&
              bytes[0] == 0xF0 &&
              bytes[1] == 0x7F &&
              bytes[3] == 0x02 &&
              bytes.last == 0xF7 &&
              MSCCommand(rawValue: bytes[5]) != nil else {
            return nil
        }
        
        // Extract device ID and format
        let deviceID = bytes[2]
        let format = bytes[4]
        let command = MSCCommand(rawValue: bytes[5])!
        
        // Extract data (excluding header and footer)
        let data = Array(bytes[6..<bytes.count-1])
        
        // Split data by 0x00 separator
        let pieces = data.split(separator: 0, omittingEmptySubsequences: false)
        
        // Convert each piece to ASCII string
        func ascii(_ piece: ArraySlice<UInt8>) -> String {
            return String(piece.map { Character(UnicodeScalar($0)) })
        }
        
        // Extract cue and list
        let cue = !pieces.isEmpty && !pieces[0].isEmpty ? ascii(pieces[0]) : nil
        let list = pieces.count > 1 && !pieces[1].isEmpty ? ascii(pieces[1]) : nil
        
        return MSCMessage(deviceID: deviceID, format: format, command: command, cue: cue, list: list)
    }
    
    public static func matches(_ message: MSCMessage, myDeviceID: UInt8) -> Bool {
        return message.deviceID == myDeviceID || message.deviceID == 0x7F
    }
}