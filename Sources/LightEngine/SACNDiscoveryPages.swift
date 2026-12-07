import Foundation

public enum SACNDiscoveryPages {
    public static func pages(universeCount: Int) -> Int {
        if universeCount <= 0 {
            return 1
        } else {
            return (universeCount + 511) / 512
        }
    }
}
