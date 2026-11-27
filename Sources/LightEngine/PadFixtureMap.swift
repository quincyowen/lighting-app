import Foundation

public enum PadFixtureMap {
    public static func assign(positions: [String: [Double]], cols: Int, rows: Int) -> [String] {
        var out = Array(repeating: "", count: cols * rows)
        
        for id in positions.keys.sorted() {
            let pos = positions[id]!
            guard pos.count >= 2 else { continue }
            
            let c = PadGrid.cell(x: pos[0], y: pos[1], cols: cols, rows: rows)
            let i = PadGrid.index(c, cols: cols)
            
            if out[i].isEmpty {
                out[i] = id
            }
        }
        
        return out
    }
    
    public static func filledCount(_ map: [String]) -> Int {
        return map.filter { !$0.isEmpty }.count
    }
}