import Foundation

public enum AbsoluteDMXChannel {
    public static func absolute(universe: Int, channel: Int) -> Int? {
        guard universe >= 1, channel >= 1, channel <= 512 else {
            return nil
        }
        return (universe - 1) * 512 + channel
    }

    public static func split(_ absolute: Int) -> (universe: Int, channel: Int)? {
        guard absolute >= 1 else {
            return nil
        }
        let universe = (absolute - 1) / 512 + 1
        let channel = (absolute - 1) % 512 + 1
        return (universe, channel)
    }
}
