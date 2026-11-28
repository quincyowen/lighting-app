import Foundation

public enum ArtNetAddress {
    public static func portAddress(net: Int, subnet: Int, universe: Int) -> Int {
        ((net & 0x7F) << 8) | ((subnet & 0xF) << 4) | (universe & 0xF)
    }
    
    public static func split(_ port: Int) -> [Int] {
        [(port >> 8) & 0x7F, (port >> 4) & 0xF, port & 0xF]
    }
    
    public static func fromOneBased(_ universe: Int) -> Int {
        max(0, universe - 1)
    }
    
    public static func format(_ port: Int) -> String {
        let p = split(port)
        return "\(p[0]):\(p[1]):\(p[2])"
    }
}