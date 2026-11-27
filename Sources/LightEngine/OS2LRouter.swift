import Foundation

public struct OS2LState: Equatable {
    public var bpm: Double = 0
    public var beatPos: Int = 0
    public var buttons: [String: Bool] = [:]
    public var commands: [Int: Double] = [:]
    public init() {}
}

public enum OS2LRouter {
    public static func apply(_ event: OS2LEvent, to state: inout OS2LState) -> Bool {
        switch event {
        case let .beat(change, pos, bpm, _):
            if bpm > 0 {
                state.bpm = bpm
            }
            state.beatPos = pos
            return true
        case let .button(name, on):
            state.buttons[name] = on
            return false
        case let .command(id, param):
            state.commands[id] = param
            return false
        }
    }
}