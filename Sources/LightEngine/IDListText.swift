import Foundation

public enum IDListText {
    public static func text(_ ids: [Int]) -> String {
        let sortedUniqueIds = Array(Set(ids)).sorted()
        var result: [String] = []
        var start: Int?
        var end: Int?
        
        for id in sortedUniqueIds {
            if start == nil {
                start = id
                end = id
            } else if id == end! + 1 {
                end = id
            } else {
                if start! == end! {
                    result.append("\(start!)")
                } else {
                    result.append("\(start!)-\(end!)")
                }
                start = id
                end = id
            }
        }
        
        if let start = start, let end = end {
            if start == end {
                result.append("\(start)")
            } else {
                result.append("\(start)-\(end)")
            }
        }
        
        return result.joined(separator: ", ")
    }
}
