import Foundation

public enum WaveformPeaks {
    /// Each element is [min, max] for one bucket.
    public static func peaks(_ samples: [Float], buckets: Int) -> [[Float]] {
        guard buckets > 0 && !samples.isEmpty else {
            return []
        }
        
        let count = samples.count
        let n = min(buckets, count)
        var result: [[Float]] = []
        
        for i in 0..<n {
            let start = i * count / n
            let end = (i + 1) * count / n
            
            let bucketSamples = Array(samples[start..<end])
            let minVal = bucketSamples.min() ?? 0
            let maxVal = bucketSamples.max() ?? 0
            
            result.append([minVal, maxVal])
        }
        
        return result
    }
    
    public static func normalized(_ peaks: [[Float]]) -> [[Float]] {
        guard !peaks.isEmpty else {
            return []
        }
        
        var maxValue: Float = 0
        for bucket in peaks {
            for value in bucket {
                maxValue = max(maxValue, abs(value))
            }
        }
        
        if maxValue == 0 {
            return peaks
        }
        
        return peaks.map { bucket in
            bucket.map { $0 / maxValue }
        }
    }
}