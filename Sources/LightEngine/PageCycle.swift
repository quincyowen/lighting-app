import Foundation

public enum PageCycle {
    /// Next visible page index from current (forward = +1, else -1) with wrap. nil when no page is visible.
    public static func next(from current: Int, hidden: [Bool], forward: Bool = true) -> Int?
    {
        let n = hidden.count
        if n == 0 {
            return nil
        }
        
        for k in 1...n {
            let i = ((current + (forward ? k : -k)) % n + n) % n
            if !hidden[i] {
                return i
            }
        }
        
        return nil
    }
    
    /// 1-based page number → index, or nil when out of range or hidden.
    public static func jump(to number: Int, hidden: [Bool]) -> Int?
    {
        let i = number - 1
        if i < 0 || i >= hidden.count || hidden[i] {
            return nil
        }
        return i
    }
}