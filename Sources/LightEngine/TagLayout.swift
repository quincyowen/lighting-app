import Foundation

public enum TagLayout {
    public struct Tag: Equatable {
        public let x: Double
        public let y: Double
        public let width: Double
        public let height: Double
        public init(x: Double, y: Double, width: Double, height: Double) {
            self.x = x
            self.y = y
            self.width = width
            self.height = height
        }
    }
    /// A y for every tag (same order as the input) so that no two tags overlap. Tags only move down.
    public static func place(_ tags: [Tag], gap: Double = 0) -> [Double] {
        // Sort tags by y, then x, then input index
        let sortedTags = tags.enumerated().map { (index, tag) in
            (index: index, tag: tag)
        }.sorted { tag1, tag2 in
            if tag1.tag.y != tag2.tag.y {
                return tag1.tag.y < tag2.tag.y
            }
            if tag1.tag.x != tag2.tag.x {
                return tag1.tag.x < tag2.tag.x
            }
            return tag1.index < tag2.index
        }
        
        // Keep track of placed tags with their new y positions
        var placedTags: [(tag: Tag, newY: Double)] = []
        var result = Array(repeating: 0.0, count: tags.count)
        
        for (index, tag) in sortedTags {
            var newY = tag.y
            
            // Scan placed tags to check for collisions
            var restartScan = true
            while restartScan {
                restartScan = false
                for placed in placedTags {
                    let p = placed.tag
                    let py = placed.newY
                    
                    // Check for collision
                    if tag.x < p.x + p.width && p.x < tag.x + tag.width &&
                       newY < py + p.height + gap && py < newY + tag.height + gap {
                        // Collision found, move the tag down
                        newY = py + p.height + gap
                        restartScan = true
                        break
                    }
                }
            }
            
            placedTags.append((tag: tag, newY: newY))
            result[index] = newY
        }
        
        return result
    }
}