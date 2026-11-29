import Foundation

public enum VersionCompare {
    public static func compare(_ a: String, _ b: String) -> Int {
        let piecesA = a.split(separator: ".").map { String($0) }
        let piecesB = b.split(separator: ".").map { String($0) }
        
        let maxCount = max(piecesA.count, piecesB.count)
        
        for i in 0..<maxCount {
            let valueA = i < piecesA.count ? Int(piecesA[i]) ?? 0 : 0
            let valueB = i < piecesB.count ? Int(piecesB[i]) ?? 0 : 0
            
            if valueA < valueB {
                return -1
            } else if valueA > valueB {
                return 1
            }
        }
        
        return 0
    }
}