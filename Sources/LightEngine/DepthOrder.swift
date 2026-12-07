import Foundation

public enum DepthOrder {
    public static func backToFront(_ screen: [ScreenPos?]) -> [Int] {
        var pairs: [(index: Int, depth: Double)] = []
        
        for (index, pos) in screen.enumerated() {
            if let pos = pos, pos.depth > 0 {
                pairs.append((index: index, depth: pos.depth))
            }
        }
        
        pairs.sort { a, b in
            if a.depth != b.depth {
                return a.depth > b.depth
            } else {
                return a.index < b.index
            }
        }
        
        return pairs.map { $0.index }
    }
}