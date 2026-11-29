import Foundation

public enum CyclicIndex {
    public static func offset(_ index: Int, by step: Int, count: Int) -> Int {
        if count <= 0 {
            return 0
        }
        let offset = (index + step) % count
        return offset >= 0 ? offset : offset + count
    }
    
    public static func next(_ index: Int, count: Int) -> Int {
        return offset(index, by: 1, count: count)
    }
    
    public static func previous(_ index: Int, count: Int) -> Int {
        return offset(index, by: -1, count: count)
    }
    
    public static func distance(from a: Int, to b: Int, count: Int) -> Int {
        if count <= 0 {
            return 0
        }
        let distance = (b - a) % count
        return distance >= 0 ? distance : distance + count
    }
}
