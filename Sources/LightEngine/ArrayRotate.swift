import Foundation

public enum ArrayRotate {
    public static func rotated<T>(_ items: [T], by steps: Int) -> [T] {
        guard !items.isEmpty else { return [] }
        
        let n = items.count
        let s = ((steps % n) + n) % n
        return Array(items[s...]) + Array(items[..<s])
    }
    
    public static func pingPong<T>(_ items: [T]) -> [T] {
        guard items.count > 1 else { return items }
        
        return items + items.dropLast().dropFirst().reversed()
    }
}