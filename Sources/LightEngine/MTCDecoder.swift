import Foundation

public struct MTCDecoder: Equatable {
    public var pieces: [Int]
    
    public init() {
        self.pieces = Array(repeating: -1, count: 8)
    }
    
    public mutating func feed(_ dataByte: UInt8) -> [Int]? {
        let piece = Int(dataByte >> 4) & 7
        let value = Int(dataByte & 0x0F)
        pieces[piece] = value
        
        if piece != 7 || pieces.contains(-1) {
            return nil
        }
        
        let frames = pieces[0] | ((pieces[1] & 1) << 4)
        let seconds = pieces[2] | ((pieces[3] & 3) << 4)
        let minutes = pieces[4] | ((pieces[5] & 3) << 4)
        let hours = pieces[6] | ((pieces[7] & 1) << 4)
        let rate = (pieces[7] >> 1) & 3
        
        pieces = Array(repeating: -1, count: 8)
        
        return [hours, minutes, seconds, frames, MTCDecoder.fps(rateBits: rate)]
    }
    
    public static func fps(rateBits: Int) -> Int {
        switch rateBits {
        case 0: return 24
        case 1: return 25
        case 2: return 30
        case 3: return 30
        default: return 30
        }
    }
}