import Foundation

public enum BeamRange {
    public static func parse(_ text: String) -> [Int] {
        let pieces = text.split(separator: ",", omittingEmptySubsequences: false)
        var result: [Int] = []
        
        for piece in pieces {
            let s = String(piece.filter { $0 != " " })
            let parts = s.split(separator: "-", omittingEmptySubsequences: false)
            
            if parts.count == 1, let number = Int(parts[0]) {
                if number >= 1 {
                    result.append(number)
                }
            } else if parts.count == 2,
                      let first = Int(parts[0]),
                      let second = Int(parts[1]) {
                let minNum = min(first, second)
                let maxNum = max(first, second)
                for i in minNum...maxNum {
                    if i >= 1 {
                        result.append(i)
                    }
                }
            }
        }
        
        return Array(Set(result)).sorted()
    }
    
    public static func format(_ numbers: [Int]) -> String {
        let sorted = Array(Set(numbers)).sorted()
        if sorted.isEmpty {
            return ""
        }
        
        var runs: [[Int]] = []
        var currentRun: [Int] = [sorted[0]]
        
        for i in 1..<sorted.count {
            if sorted[i] == currentRun.last! + 1 {
                currentRun.append(sorted[i])
            } else {
                runs.append(currentRun)
                currentRun = [sorted[i]]
            }
        }
        runs.append(currentRun)
        
        return runs.map { run in
            if run.count == 1 {
                return "\(run[0])"
            } else {
                return "\(run[0])-\(run.last!)"
            }
        }.joined(separator: ", ")
    }
}