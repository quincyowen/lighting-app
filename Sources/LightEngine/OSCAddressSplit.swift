import Foundation

public enum OSCAddressSplit {
    public static func parts(_ address: String) -> [String]? {
        guard address.hasPrefix("/") else {
            return nil
        }
        
        let components = address.components(separatedBy: "/")
        let nonEmptyComponents = components.filter { !$0.isEmpty }
        
        return nonEmptyComponents.dropFirst().map { String($0) }
    }
}
