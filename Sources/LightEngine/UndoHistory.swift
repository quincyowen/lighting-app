import Foundation

public struct UndoHistory<T: Equatable>: Equatable {
    public private(set) var past: [T]
    public private(set) var future: [T]
    public let limit: Int
    public init(limit: Int) {
        self.past = []
        self.future = []
        self.limit = max(1, limit)
    }
    public var canUndo: Bool { get {
        !past.isEmpty
    }}
    public var canRedo: Bool { get {
        !future.isEmpty
    }}
    public mutating func record(_ state: T) {
        past.append(state)
        if past.count > limit {
            past.removeFirst(past.count - limit)
        }
        future = []
    }
    public mutating func undo(current: T) -> T? {
        guard !past.isEmpty else {
            return nil
        }
        let s = past.removeLast()
        future.append(current)
        return s
    }
    public mutating func redo(current: T) -> T? {
        guard !future.isEmpty else {
            return nil
        }
        let s = future.removeLast()
        past.append(current)
        return s
    }
}