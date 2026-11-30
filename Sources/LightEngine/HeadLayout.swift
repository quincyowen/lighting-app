import Foundation

public enum HeadLayout {
    /// 0-based DMX offset of channel `channel` in head `head`.
    public static func offset(head: Int, channel: Int, master: Int, perHead: Int, heads: Int) -> Int?
    {
        let masterChannels = max(0, master)
        let channelsPerHead = max(0, perHead)
        let totalHeads = max(0, heads)
        
        // Check if head and channel are valid
        guard head >= 0 && head < totalHeads && channel >= 0 && channel < channelsPerHead else {
            return nil
        }
        
        return masterChannels + head * channelsPerHead + channel
    }
    
    public static func footprint(master: Int, perHead: Int, heads: Int) -> Int
    {
        let masterChannels = max(0, master)
        let channelsPerHead = max(0, perHead)
        let totalHeads = max(0, heads)
        
        return masterChannels + channelsPerHead * totalHeads
    }
    
    /// [head, channel] for a 0-based offset; head is -1 for master channels.
    public static func locate(_ offset: Int, master: Int, perHead: Int, heads: Int) -> [Int]?
    {
        guard offset >= 0 else {
            return nil
        }
        
        let masterChannels = max(0, master)
        let channelsPerHead = max(0, perHead)
        let totalHeads = max(0, heads)
        
        // If offset is within master channels range
        if offset < masterChannels {
            return [-1, offset]
        }
        
        // If there are no channels per head, can't locate
        guard channelsPerHead > 0 else {
            return nil
        }
        
        // Calculate relative position after master channels
        let rel = offset - masterChannels
        let h = rel / channelsPerHead
        
        // Check if head is valid
        guard h < totalHeads else {
            return nil
        }
        
        let channel = rel % channelsPerHead
        return [h, channel]
    }
}