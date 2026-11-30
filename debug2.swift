import Foundation

public enum PitchBendFader {
    public static func decode(_ bytes: [UInt8]) -> [Double]? {
        print("Input bytes: [\(bytes[0]), \(bytes[1]), \(bytes[2])]")

        guard bytes.count == 3 else {
            print("Wrong count")
            return nil
        }
        
        let statusByte = bytes[0]
        print("statusByte = \(statusByte)")
        
        guard (statusByte & 0xF0) == 0xE0 else {
            print("Wrong status byte")
            return nil
        }
        
        let fader = statusByte & 0x0F
        print("fader = \(fader)")
        
        guard fader <= 8 else {
            print("Fader out of range")
            return nil
        }
        
        let byte1 = bytes[1]
        let byte2 = bytes[2]
        
        print("byte1 = \(byte1), byte2 = \(byte2)")
        
        guard byte1 < 0x80 && byte2 < 0x80 else {
            print("Bytes not less than 0x80")
            return nil
        }
        
        let v = byte1 | (byte2 << 7)
        print("v = \(byte1) | (\(byte2) << 7) = \(v)")
        
        let level = Double(v) / 16383
        print("level = \(level)")
        
        return [Double(fader), level]
    }
}

let result = PitchBendFader.decode([0xE3, 0x00, 0x40])
print("Final result: \(String(describing: result))")