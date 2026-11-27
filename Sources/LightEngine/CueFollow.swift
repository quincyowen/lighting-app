import Foundation

public enum CueFollow {
    public static func autoGoAt(cueStart: Double, delay: Double, fade: Double, wait: Double?, afterCompletion: Bool) -> Double?
    {
        guard let wait = wait else {
            return nil
        }
        
        let w = max(0, wait)
        
        if afterCompletion {
            return cueStart + max(0, delay) + max(0, fade) + w
        } else {
            return cueStart + w
        }
    }
    
    public static func chain(start: Double, cues: [[Double]]) -> [Double]
    {
        if cues.isEmpty {
            return []
        }
        
        var times = [start]
        
        for i in 0..<(cues.count - 1) {
            let cue = cues[i]
            if cue[2] < 0 {
                break
            }
            
            let nextTime = autoGoAt(
                cueStart: times.last!,
                delay: cue[0],
                fade: cue[1],
                wait: cue[2],
                afterCompletion: true
            )!
            
            times.append(nextTime)
        }
        
        return times
    }
}