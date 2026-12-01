import Foundation

public enum NaturalOrder {
    /// true when a sorts before b.
    public static func less(_ a: String, _ b: String) -> Bool {
        let ca = chunks(a)
        let cb = chunks(b)
        let n = min(ca.count, cb.count)
        
        for i in 0..<n {
            let chunkA = ca[i]
            let chunkB = cb[i]
            
            if isNumberChunk(chunkA) && isNumberChunk(chunkB) {
                let vx = Int(chunkA) ?? 0
                let vy = Int(chunkB) ?? 0
                if vx != vy {
                    return vx < vy
                }
            } else if isNumberChunk(chunkA) {
                return true
            } else if isNumberChunk(chunkB) {
                return false
            } else {
                if chunkA.lowercased() != chunkB.lowercased() {
                    return chunkA.lowercased() < chunkB.lowercased()
                }
            }
        }
        
        if ca.count != cb.count {
            return ca.count < cb.count
        }
        
        return a < b
    }
    
    public static func sorted(_ names: [String]) -> [String] {
        return names.sorted { less($0, $1) }
    }
    
    private static func chunks(_ s: String) -> [String] {
        var chunks: [String] = []
        var currentChunk = ""
        
        for ch in s {
            if ch.isASCII && ch.isNumber {
                if currentChunk.isEmpty || isNumberChunk(currentChunk) {
                    currentChunk.append(ch)
                } else {
                    chunks.append(currentChunk)
                    currentChunk = String(ch)
                }
            } else {
                if currentChunk.isEmpty || !isNumberChunk(currentChunk) {
                    currentChunk.append(ch)
                } else {
                    chunks.append(currentChunk)
                    currentChunk = String(ch)
                }
            }
        }
        
        if !currentChunk.isEmpty {
            chunks.append(currentChunk)
        }
        
        return chunks
    }
    
    private static func isNumberChunk(_ chunk: String) -> Bool {
        return !chunk.isEmpty && chunk.allSatisfy { $0.isASCII && $0.isNumber }
    }
}
