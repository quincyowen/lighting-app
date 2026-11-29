import Foundation

public enum ProfileValidate {
    public struct Channel {
        public var name: String
        /// 1-based offset within the mode.
        public var offset: Int
        public var fineOffset: Int?
        public init(name: String, offset: Int, fineOffset: Int? = nil) {
            self.name = name
            self.offset = offset
            self.fineOffset = fineOffset
        }
    }
    public static func problems(_ channels: [Channel], footprint: Int) -> [String] {
        var result: [String] = []
        
        // Handle empty channels case first
        if channels.isEmpty {
            result.append("no channels")
            return result
        }
        
        // Pass 1
        for channel in channels {
            if channel.offset < 1 || channel.offset > footprint {
                result.append("\(channel.name): offset \(channel.offset) outside 1...\(footprint)")
            }
            if let fine = channel.fineOffset {
                if fine < 1 || fine > footprint {
                    result.append("\(channel.name): fine offset \(fine) outside 1...\(footprint)")
                }
                if fine == channel.offset {
                    result.append("\(channel.name): fine offset equals coarse")
                }
            }
        }
        
        // Pass 2
        var offsetToChannels: [Int: [String]] = [:]
        for channel in channels {
            // Add coarse offset
            if channel.offset >= 1 && channel.offset <= footprint {
                if offsetToChannels[channel.offset] == nil {
                    offsetToChannels[channel.offset] = []
                }
                // Only add the channel name once per offset
                if !offsetToChannels[channel.offset]!.contains(channel.name) {
                    offsetToChannels[channel.offset]?.append(channel.name)
                }
            }
            
            // Add fine offset if present and valid
            if let fine = channel.fineOffset, fine >= 1 && fine <= footprint {
                if offsetToChannels[fine] == nil {
                    offsetToChannels[fine] = []
                }
                // Only add the channel name once per offset
                if !offsetToChannels[fine]!.contains(channel.name) {
                    offsetToChannels[fine]?.append(channel.name)
                }
            }
        }
        
        for (offset, names) in offsetToChannels.sorted(by: { $0.key < $1.key }) {
            if names.count > 1 {
                result.append("offset \(offset) used by \(names.joined(separator: ", "))")
            }
        }
        
        // Pass 3
        var unusedOffsets: [Int] = []
        for i in 1...footprint {
            if offsetToChannels[i] == nil {
                unusedOffsets.append(i)
            }
        }
        if !unusedOffsets.isEmpty {
            result.append("unused offsets: \(unusedOffsets.map { "\($0)" }.joined(separator: ", "))")
        }
        
        return result
    }
}