import Foundation

public enum ClampIndex {
    public static func clamp(_ index: Int, count: Int) -> Int? {
        if count <= 0 {
            return nil
        } else {
            return min(max(index, 0), count - 1)
        }
    }
}
