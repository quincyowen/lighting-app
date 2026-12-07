import Foundation

public enum SACNUniverseValid {
    public static func isValid(_ universe: Int) -> Bool {
        return universe >= 1 && universe <= 63999
    }
}
