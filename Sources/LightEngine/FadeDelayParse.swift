import Foundation

public enum FadeDelayParse {
    /// Returns [fadeIn, fadeOut] or nil.
    public static func parse(_ text: String) -> [Double]? {
        let components = text.components(separatedBy: "/")
        guard components.count <= 2 else { return nil }
        
        let trimmedComponents = components.map { $0.trimmingCharacters(in: .whitespaces) }
        let doubleComponents = trimmedComponents.compactMap { Double($0) }
        
        guard doubleComponents.count == components.count, doubleComponents.allSatisfy({ $0 >= 0 }) else { return nil }
        
        if doubleComponents.count == 1 {
            return [doubleComponents[0], doubleComponents[0]]
        } else {
            return doubleComponents
        }
    }
}
