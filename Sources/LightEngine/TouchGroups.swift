import Foundation

public enum TouchGroups {
    public struct Box: Equatable {
        public let id: String
        public let x: Double
        public let y: Double
        public let w: Double
        public let h: Double
        public init(id: String, x: Double, y: Double, w: Double, h: Double) {
            self.id = id
            self.x = x
            self.y = y
            self.w = w
            self.h = h
        }
    }
    
    public static func touches(_ a: Box, _ b: Box) -> Bool {
        let xo = min(a.x + a.w, b.x + b.w) - max(a.x, b.x)
        let yo = min(a.y + a.h, b.y + b.h) - max(a.y, b.y)
        return xo >= 0 && yo >= 0 && (xo > 0 || yo > 0)
    }
    
    /// Connected groups of ids (touching is transitive).
    public static func groups(_ boxes: [Box]) -> [[String]] {
        guard !boxes.isEmpty else {
            return []
        }
        
        // Create a graph where each node is an index and edges represent touching
        var adjacencyList: [Int: [Int]] = [:]
        
        for i in boxes.indices {
            for j in boxes.indices where i < j {
                if touches(boxes[i], boxes[j]) {
                    adjacencyList[i, default: []].append(j)
                    adjacencyList[j, default: []].append(i)
                }
            }
        }
        
        // Find connected components using BFS
        var visited: Set<Int> = []
        var result: [[String]] = []
        
        for i in boxes.indices {
            if !visited.contains(i) {
                var group: [String] = []
                var queue: [Int] = [i]
                visited.insert(i)
                
                while !queue.isEmpty {
                    let current = queue.removeFirst()
                    group.append(boxes[current].id)
                    
                    for neighbor in adjacencyList[current, default: []] {
                        if !visited.contains(neighbor) {
                            visited.insert(neighbor)
                            queue.append(neighbor)
                        }
                    }
                }
                
                result.append(group)
            }
        }
        
        return result
    }
}