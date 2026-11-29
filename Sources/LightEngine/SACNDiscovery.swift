import Foundation

public enum SACNDiscovery {
    public static let maxPerPage = 512
    public static func pages(_ universes: [Int]) -> [[Int]] {
        // Keep universes in 1...63999, remove duplicates, sort ascending, split into chunks of 512
        let filteredUniverses = Set(universes)
            .compactMap { universe in
                if (1...63999).contains(universe) {
                    return universe
                }
                return nil
            }
            .sorted()
        
        // If nothing is left, return [[]] (one empty page)
        if filteredUniverses.isEmpty {
            return [[]]
        }
        
        // Split into chunks of 512
        var pages: [[Int]] = []
        for i in stride(from: 0, to: filteredUniverses.count, by: maxPerPage) {
            let end = min(i + maxPerPage, filteredUniverses.count)
            pages.append(Array(filteredUniverses[i..<end]))
        }
        
        return pages
    }
    
    public static func encode(cid: [UInt8], sourceName: String, page: Int, lastPage: Int, universes: [Int]) -> [UInt8] {
        // Start with zeroed array of the correct size
        let totalLength = 120 + 2 * universes.count
        var bytes = Array(repeating: UInt8(0), count: totalLength)
        
        // [0..1] = 0x00, 0x10
        bytes[0] = 0x00
        bytes[1] = 0x10
        
        // [4..15] = ASCII "ASC-E1.17" followed by three 0 bytes
        let e117 = "ASC-E1.17"
        for (index, char) in e117.enumerated() {
            bytes[4 + index] = UInt8(char.asciiValue!)
        }
        
        // [16..17] = 0x7000 | (L - 16) as UInt16
        let lengthField = UInt16(0x7000 | (totalLength - 16))
        bytes[16] = UInt8((lengthField >> 8) & 0xFF)
        bytes[17] = UInt8(lengthField & 0xFF)
        
        // [18..21] = 0x00000008
        bytes[18] = 0x00
        bytes[19] = 0x00
        bytes[20] = 0x00
        bytes[21] = 0x08
        
        // [22..37] = cid: first 16 bytes, padded with 0 if shorter
        let cidCount = min(cid.count, 16)
        for i in 0..<cidCount {
            bytes[22 + i] = cid[i]
        }
        
        // [38..39] = 0x7000 | (L - 38) as UInt16
        let lengthField2 = UInt16(0x7000 | (totalLength - 38))
        bytes[38] = UInt8((lengthField2 >> 8) & 0xFF)
        bytes[39] = UInt8(lengthField2 & 0xFF)
        
        // [40..43] = 0x00000002
        bytes[40] = 0x00
        bytes[41] = 0x00
        bytes[42] = 0x00
        bytes[43] = 0x02
        
        // [44..107] = sourceName UTF-8, at most 63 bytes, rest 0
        let utf8SourceName = sourceName.utf8
        let sourceNameCount = min(utf8SourceName.count, 63)
        var index = 0
        for char in utf8SourceName.prefix(sourceNameCount) {
            bytes[44 + index] = char
            index += 1
        }
        
        // [112..113] = 0x7000 | (L - 112) as UInt16
        let lengthField3 = UInt16(0x7000 | (totalLength - 112))
        bytes[112] = UInt8((lengthField3 >> 8) & 0xFF)
        bytes[113] = UInt8(lengthField3 & 0xFF)
        
        // [114..117] = 0x00000001
        bytes[114] = 0x00
        bytes[115] = 0x00
        bytes[116] = 0x00
        bytes[117] = 0x01
        
        // [118] = UInt8(page & 0xFF)
        bytes[118] = UInt8(page & 0xFF)
        
        // [119] = UInt8(lastPage & 0xFF)
        bytes[119] = UInt8(lastPage & 0xFF)
        
        // From 120: each universe as UInt16 (UInt16(truncatingIfNeeded:))
        for (i, universe) in universes.enumerated() {
            let offset = 120 + i * 2
            let uni = UInt16(truncatingIfNeeded: universe)
            bytes[offset] = UInt8((uni >> 8) & 0xFF)
            bytes[offset + 1] = UInt8(uni & 0xFF)
        }
        
        return bytes
    }
    
    public static func decode(_ bytes: [UInt8]) -> (page: Int, lastPage: Int, universes: [Int])? {
        // Return nil unless: count >= 120, (count - 120) is even, [18..21] == 0,0,0,8, [40..43] == 0,0,0,2, [114..117] == 0,0,0,1
        guard bytes.count >= 120 else {
            return nil
        }
        
        guard (bytes.count - 120) % 2 == 0 else {
            return nil
        }
        
        guard bytes[18] == 0 && bytes[19] == 0 && bytes[20] == 0 && bytes[21] == 8 else {
            return nil
        }
        
        guard bytes[40] == 0 && bytes[41] == 0 && bytes[42] == 0 && bytes[43] == 2 else {
            return nil
        }
        
        guard bytes[114] == 0 && bytes[115] == 0 && bytes[116] == 0 && bytes[117] == 1 else {
            return nil
        }
        
        // Return (page: [118], lastPage: [119], universes from 120 on)
        let page = Int(bytes[118])
        let lastPage = Int(bytes[119])
        
        let universeCount = (bytes.count - 120) / 2
        var universes: [Int] = []
        universes.reserveCapacity(universeCount)
        
        for i in 0..<universeCount {
            let offset = 120 + i * 2
            let universe = (Int(bytes[offset]) << 8) | Int(bytes[offset + 1])
            universes.append(universe)
        }
        
        return (page: page, lastPage: lastPage, universes: universes)
    }
}