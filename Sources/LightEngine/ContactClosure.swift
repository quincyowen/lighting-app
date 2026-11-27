import Foundation

public enum ContactClosure {
    public static func presses(previous: [Bool], current: [Bool]) -> [Int] {
        let n = max(previous.count, current.count)
        var result: [Int] = []
        
        for i in 0..<n {
            let p = i < previous.count ? previous[i] : false
            let c = i < current.count ? current[i] : false
            
            if !p && c {
                result.append(i)
            }
        }
        
        return result
    }
    
    public static func releases(previous: [Bool], current: [Bool]) -> [Int] {
        let n = max(previous.count, current.count)
        var result: [Int] = []
        
        for i in 0..<n {
            let p = i < previous.count ? previous[i] : false
            let c = i < current.count ? current[i] : false
            
            if p && !c {
                result.append(i)
            }
        }
        
        return result
    }
    
    public static func debounce(_ samples: [Bool], stableCount: Int) -> Bool? {
        if samples.isEmpty {
            return nil
        }
        
        if stableCount <= 0 {
            return samples.last
        }
        
        if samples.count < stableCount {
            return nil
        }
        
        let tail = Array(samples.suffix(stableCount))
        let firstValue = tail.first
        
        if tail.allSatisfy({ $0 == firstValue }) {
            return firstValue
        }
        
        return nil
    }
}