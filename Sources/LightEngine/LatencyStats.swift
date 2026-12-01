import Foundation

public enum LatencyStats {
    /// samples: round-trip times in milliseconds, nil = no reply.
    public static func text(_ samples: [Double?]) -> String {
        if samples.isEmpty {
            return "no samples"
        }
        
        var got: [Double] = []
        var lost = 0
        
        for sample in samples {
            if let value = sample {
                got.append(value)
            } else {
                lost += 1
            }
        }
        
        let lossPct = Int((Double(lost) * 100 / Double(samples.count)).rounded())
        
        if got.isEmpty {
            return "no replies (\(lossPct)% loss)"
        }
        
        let mn = got.min() ?? 0.0
        let mx = got.max() ?? 0.0
        let avg = got.reduce(0.0, +) / Double(got.count)
        
        var jitter = 0.0
        if got.count > 1 {
            for i in 1..<got.count {
                jitter += abs(got[i] - got[i - 1])
            }
            jitter /= Double(got.count - 1)
        }
        
        return String(format: "min %.1f / avg %.1f / max %.1f ms, jitter %.1f ms, %d%% loss", mn, avg, mx, jitter, lossPct)
    }
}
