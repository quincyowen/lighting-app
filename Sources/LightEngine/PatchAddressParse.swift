import Foundation

public struct PatchAddress: Equatable {
    public var universe: Int
    public var channel: Int
    public init(universe: Int, channel: Int) {
        self.universe = universe
        self.channel = channel
    }
}

public enum PatchAddressParse {
    public static func parse(_ text: String) -> PatchAddress? {
        let t = text.trimmingCharacters(in: .whitespaces)
        
        if t.isEmpty {
            return nil
        }
        
        if let separatorIndex = t.firstIndex(where: { ".:/".contains($0) }) {
            let universeString = t.prefix(upTo: separatorIndex).trimmingCharacters(in: .whitespaces)
            let channelString = t.suffix(from: t.index(after: separatorIndex)).trimmingCharacters(in: .whitespaces)
            
            guard let universe = Int(universeString), let channel = Int(channelString) else {
                return nil
            }
            
            if universe < 1 || channel < 1 || channel > 512 {
                return nil
            }
            
            return PatchAddress(universe: universe, channel: channel)
        } else {
            if let channel = Int(t) {
                if channel < 1 || channel > 512 {
                    return nil
                }
                return PatchAddress(universe: 1, channel: channel)
            } else {
                return nil
            }
        }
    }
}
