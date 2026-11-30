import Foundation

public struct DMXInputBinding: Equatable {
    public var universe: Int
    /// 1-based DMX channel.
    public var channel: Int
    public var control: String
    public init(universe: Int, channel: Int, control: String) {
        self.universe = universe
        self.channel = channel
        self.control = control
    }
}

public enum DMXInputMap {
    /// Control → new value 0...1 for bindings whose slot changed enough.
    public static func changes(bindings: [DMXInputBinding], previous: [Int: [UInt8]], current: [Int: [UInt8]], threshold: Int) -> [String: Double] {
        let t = max(1, threshold)
        var result: [String: Double] = [:]
        
        for binding in bindings {
            let index = binding.channel - 1
            guard let currentUniverse = current[binding.universe] else {
                continue
            }
            if index >= currentUniverse.count {
                continue
            }
            
            let new = Int(currentUniverse[index])
            let old = previous[binding.universe]?[index]
            
            if old == nil || abs(new - Int(old!)) >= t {
                result[binding.control] = Double(new) / 255.0
            }
        }
        
        return result
    }
}