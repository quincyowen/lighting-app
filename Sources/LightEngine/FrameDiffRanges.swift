import Foundation

public struct ChannelRun: Equatable {
    public var start: Int
    public var count: Int
    public init(start: Int, count: Int) {
        self.start = start
        self.count = count
    }
}

public enum FrameDiffRanges {
    public static func runs(old: [UInt8], new: [UInt8], mergeGap: Int) -> [ChannelRun] {
        let maxCount = max(old.count, new.count)
        var changedChannels: [Int] = []
        
        for i in 0..<maxCount {
            let oldVal = i < old.count ? old[i] : 0
            let newVal = i < new.count ? new[i] : 0
            
            if oldVal != newVal {
                changedChannels.append(i + 1) // Channel numbers are 1-based
            }
        }
        
        // If no channels changed, return empty array
        if changedChannels.isEmpty {
            return []
        }
        
        // Group consecutive channels into runs
        var runs: [ChannelRun] = []
        var start = changedChannels[0]
        var count = 1
        
        for i in 1..<changedChannels.count {
            if changedChannels[i] == changedChannels[i-1] + 1 {
                // Consecutive channel, extend current run
                count += 1
            } else {
                // Non-consecutive channel, save current run and start new one
                runs.append(ChannelRun(start: start, count: count))
                start = changedChannels[i]
                count = 1
            }
        }
        
        // Add the last run
        runs.append(ChannelRun(start: start, count: count))
        
        // Merge runs based on mergeGap
        if mergeGap > 0 {
            var mergedRuns: [ChannelRun] = []
            var i = 0
            
            while i < runs.count {
                let currentRun = runs[i]
                
                // Check if we should merge with the next run
                if i + 1 < runs.count {
                    let nextRun = runs[i + 1]
                    let gap = nextRun.start - (currentRun.start + currentRun.count)
                    
                    if gap <= mergeGap {
                        // Merge runs
                        let newStart = currentRun.start
                        let newEnd = nextRun.start + nextRun.count - 1
                        let newCount = newEnd - newStart + 1
                        
                        mergedRuns.append(ChannelRun(start: newStart, count: newCount))
                        i += 2 // Skip both runs since we merged them
                        continue
                    }
                }
                
                mergedRuns.append(currentRun)
                i += 1
            }
            
            return mergedRuns
        }
        
        return runs
    }
    
    public static func text(_ runs: [ChannelRun]) -> String {
        if runs.isEmpty {
            return "no changes"
        }
        
        return runs.map { run in
            if run.count == 1 {
                return "\(run.start)"
            } else {
                let end = run.start + run.count - 1
                return "\(run.start)-\(end)"
            }
        }.joined(separator: ", ")
    }
}