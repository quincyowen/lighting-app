import Foundation

public struct ModeSwitchResult: Equatable {
    public var values: [String: Double]
    public var dropped: [String]
    public init(values: [String: Double], dropped: [String]) {
        self.values = values
        self.dropped = dropped
    }
}

public enum ModeSwitch {
    public static func remap(_ values: [String: Double], to attributes: [String]) -> ModeSwitchResult {
        var out: [String: Double] = [:]
        var used = Set<String>()
        let keys = values.keys.sorted()
        for attr in attributes {
            if let k = keys.first(where: { $0.lowercased() == attr.lowercased() }) {
                out[attr] = values[k]!
                used.insert(k)
            }
        }
        let lower = Set(attributes.map { $0.lowercased() })
        if let dk = keys.first(where: { $0.lowercased() == "dimmer" }), !lower.contains("dimmer"),
           lower.contains("red"), lower.contains("green"), lower.contains("blue") {
            let d = values[dk]!
            for attr in attributes where ["red", "green", "blue"].contains(attr.lowercased()) {
                if let v = out[attr] { out[attr] = v * d }
            }
            used.insert(dk)
        }
        return ModeSwitchResult(values: out, dropped: keys.filter { !used.contains($0) })
    }
}

