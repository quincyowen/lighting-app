import Foundation

public enum TapTempoRun {
    public static func bpm(taps: [Double], maxTaps: Int) -> Double?
    {
        guard !taps.isEmpty else { return nil }
        
        var run: [Double] = []
        var i = taps.count - 1
        
        // Build the trailing run by walking backwards through taps
        while i >= 0 {
            let tap = taps[i]
            
            // If run is empty, start it with this tap
            if run.isEmpty {
                run.append(tap)
            } else {
                // Check if we can add this tap to the front of the run
                let firstTap = run.first!
                if (firstTap - tap) <= 2 && run.count < maxTaps {
                    run.insert(tap, at: 0)
                } else {
                    break
                }
            }
            
            i -= 1
        }
        
        // Need at least 2 taps in the run
        guard run.count >= 2 else { return nil }
        
        let firstTap = run.first!
        let lastTap = run.last!
        let avg = (lastTap - firstTap) / Double(run.count - 1)
        
        // Average must be positive
        guard avg > 0 else { return nil }
        
        // Return BPM: 60 seconds per minute divided by average interval in seconds
        return 60 / avg
    }
}