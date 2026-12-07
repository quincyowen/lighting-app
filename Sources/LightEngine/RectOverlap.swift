import Foundation

public enum RectOverlap {
    public static func overlaps(_ a: [Double], _ b: [Double]) -> Bool {
        guard a.count == 4, b.count == 4 else {
            return false
        }
        return a[0] < b[0] + b[2] && b[0] < a[0] + a[2] && a[1] < b[1] + b[3] && b[1] < a[1] + a[3]
    }
}
