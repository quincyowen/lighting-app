import Foundation

public enum NameTokens {
    public static func tokens(_ s: String) -> [String] {
        let lowercased = s.lowercased()
        let components = lowercased.split { !$0.isLetter && !$0.isNumber }
        return components.map { String($0) }.filter { !$0.isEmpty }
    }
}
