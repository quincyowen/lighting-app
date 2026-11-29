import Foundation

public enum EditDistance {
    public static func distance(_ a: String, _ b: String) -> Int {
        let aArray = Array(a)
        let bArray = Array(b)
        let aCount = aArray.count
        let bCount = bArray.count
        if aCount == 0 { return bCount }
        if bCount == 0 { return aCount }

        var dp = Array(repeating: Array(repeating: 0, count: bCount + 1), count: 2)

        for j in 0...bCount {
            dp[0][j] = j
        }

        for i in 1...aCount {
            dp[i % 2][0] = i
            for j in 1...bCount {
                let insertCost = dp[(i - 1) % 2][j] + 1
                let deleteCost = dp[i % 2][j - 1] + 1
                let substituteCost = dp[(i - 1) % 2][j - 1] + (aArray[i - 1] == bArray[j - 1] ? 0 : 1)
                dp[i % 2][j] = min(insertCost, deleteCost, substituteCost)
            }
        }

        return dp[aCount % 2][bCount]
    }

    public static func closest(to query: String, in candidates: [String], maxDistance: Int = 2) -> String? {
        let lowerQuery = query.lowercased()
        var closestCandidate: String?
        var smallestDistance = Int.max

        for candidate in candidates {
            let lowerCandidate = candidate.lowercased()
            let distance = EditDistance.distance(lowerQuery, lowerCandidate)
            if distance <= maxDistance && distance < smallestDistance {
                smallestDistance = distance
                closestCandidate = candidate
            }
        }

        return closestCandidate
    }
}
