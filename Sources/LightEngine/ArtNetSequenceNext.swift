import Foundation

public enum ArtNetSequenceNext {
    public static func next(_ current: Int) -> Int {
        if current < 1 || current >= 255 {
            return 1
        } else {
            return current + 1
        }
    }
}
