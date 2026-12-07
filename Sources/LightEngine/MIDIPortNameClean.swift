import Foundation

public enum MIDIPortNameClean {
    public static func clean(_ name: String) -> String {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        let components = trimmedName.split(separator: " ").filter { !$0.isEmpty }
        
        guard components.count >= 3 else {
            return trimmedName
        }
        
        let lastComponent = components.last
        let secondLastComponent = components[components.count - 2]
        
        guard let lastNumber = Int(lastComponent),
              (secondLastComponent.lowercased() == "port" || secondLastComponent.lowercased() == "midi") else {
            return trimmedName
        }
        
        let resultComponents = Array(components.dropLast(2))
        return resultComponents.joined(separator: " ")
    }
}
