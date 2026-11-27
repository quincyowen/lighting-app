import Foundation

public enum OS2LEvent: Equatable {
    case beat(change: Bool, pos: Int, bpm: Double, strength: Double)
    case button(name: String, on: Bool)
    case command(id: Int, param: Double)
}

public enum OS2L {
    public static func parse(_ text: String) -> OS2LEvent?
    {
        guard let data = text.data(using: .utf8), let obj = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any], let evt = obj["evt"] as? String else { return nil }
        
        switch evt {
        case "beat":
            return .beat(change: obj["change"] as? Bool ?? false, pos: (obj["pos"] as? NSNumber)?.intValue ?? 0, bpm: (obj["bpm"] as? NSNumber)?.doubleValue ?? 0, strength: (obj["strength"] as? NSNumber)?.doubleValue ?? 0)
        case "btn":
            guard let name = obj["name"] as? String else { return nil }
            return .button(name: name, on: (obj["state"] as? String) == "on")
        case "cmd":
            guard let id = (obj["id"] as? NSNumber)?.intValue else { return nil }
            return .command(id: id, param: (obj["param"] as? NSNumber)?.doubleValue ?? 0)
        default:
            return nil
        }
    }
}