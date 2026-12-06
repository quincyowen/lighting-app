import Foundation

public enum NameTokens {
    public static func tokens(_ s: String) -> [String] {
        let lowercased = s.lowercased()
        let components = lowercased.components(separatedBy: { !$0.isLetter && !$0.isNumber })
        return components.filter { !$0.isEmpty }
    }
}
