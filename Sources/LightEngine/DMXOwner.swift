import Foundation

public struct OwnerFixture: Equatable {
    public var name: String
    public var universe: Int
    public var address: Int
    public var channels: [String]
    public init(name: String, universe: Int, address: Int, channels: [String]) {
        self.name = name
        self.universe = universe
        self.address = address
        self.channels = channels
    }
}

public enum DMXOwner {
    public static func lookup(_ fixtures: [OwnerFixture], universe: Int, address: Int) -> String?
    {
        for fixture in fixtures {
            if fixture.universe == universe,
               fixture.address <= address,
               address < fixture.address + fixture.channels.count
            {
                let channelIndex = address - fixture.address
                return "\(fixture.name) · \(fixture.channels[channelIndex])"
            }
        }
        return nil
    }
    
    public static func owners(_ fixtures: [OwnerFixture], universe: Int, address: Int) -> [String]
    {
        var result: [String] = []
        for fixture in fixtures {
            if fixture.universe == universe,
               fixture.address <= address,
               address < fixture.address + fixture.channels.count
            {
                result.append(fixture.name)
            }
        }
        return result.sorted()
    }
}