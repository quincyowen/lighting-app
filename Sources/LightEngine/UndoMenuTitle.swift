import Foundation

public enum UndoMenuTitle {
    public static func undo(_ stack: [String]) -> String {
        guard let last = stack.last?.trimmingCharacters(in: .whitespaces), !last.isEmpty else {
            return "Can't Undo"
        }
        return "Undo \(last)"
    }
    
    public static func redo(_ stack: [String]) -> String {
        guard let last = stack.last?.trimmingCharacters(in: .whitespaces), !last.isEmpty else {
            return "Can't Redo"
        }
        return "Redo \(last)"
    }
}
