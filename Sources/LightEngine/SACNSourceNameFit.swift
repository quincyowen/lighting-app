import Foundation

public enum SACNSourceNameFit {
    public static func fit(_ name: String) -> String {
        var totalBytes = 0
        var result = ""

        for char in name {
            let charBytes = String(char).utf8.count
            if totalBytes + charBytes <= 63 {
                result.append(char)
                totalBytes += charBytes
            } else {
                break
            }
        }

        return result
    }
}
