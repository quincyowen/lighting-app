import Foundation

public enum MSCRoute: Equatable {
    case go(cue: String?, list: String?)
    case stop(list: String?)
    case resume(list: String?)
    case allOff
    case ignore
}

public enum MSCRouter {
    public static func route(_ message: MSCMessage, myDeviceID: UInt8) -> MSCRoute {
        guard MSCParser.matches(message, myDeviceID: myDeviceID) else {
            return .ignore
        }
        
        switch message.command {
        case .go:
            return .go(cue: message.cue, list: message.list)
        case .stop:
            return .stop(list: message.list)
        case .resume:
            return .resume(list: message.list)
        case .allOff:
            return .allOff
        default:
            return .ignore
        }
    }
}