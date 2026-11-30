import Foundation

public struct LinkedPreset: Equatable {
    public var base: String?
    public var values: [String: Double]
    public init(base: String?, values: [String: Double]) {
        self.base = base
        self.values = values
    }
}

public enum PresetLinks {
    public static func chain(_ presets: [String: LinkedPreset], name: String) -> [String]? {
        var seen = Set<String>()
        var out: [String] = []
        var current: String? = name
        while let c = current {
            guard let p = presets[c], seen.insert(c).inserted else { return nil }
            out.append(c)
            current = p.base
        }
        return out.reversed()
    }
    public static func resolve(_ presets: [String: LinkedPreset], name: String) -> [String: Double]? {
        guard let names = chain(presets, name: name) else { return nil }
        var out: [String: Double] = [:]
        for n in names { out.merge(presets[n]!.values) { _, new in new } }
        return out
    }
}
