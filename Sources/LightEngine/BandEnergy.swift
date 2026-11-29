import Foundation

public enum BandEnergy {
    public static func binFrequency(_ bin: Int, count: Int, sampleRate: Double) -> Double {
        guard count > 0 else {
            return 0
        }
        return Double(bin) * sampleRate / (2 * Double(count))
    }
    
    public static func bands(magnitudes: [Double], sampleRate: Double, lowCut: Double = 250, highCut: Double = 4000) -> (low: Double, mid: Double, high: Double) {
        guard magnitudes.count > 0 && sampleRate > 0 else {
            return (0, 0, 0)
        }
        
        var lowEnergy = 0.0
        var midEnergy = 0.0
        var highEnergy = 0.0
        
        var lowCount = 0
        var midCount = 0
        var highCount = 0
        
        for i in 1..<magnitudes.count {
            let frequency = binFrequency(i, count: magnitudes.count, sampleRate: sampleRate)
            
            if frequency < lowCut {
                lowEnergy += magnitudes[i] * magnitudes[i]
                lowCount += 1
            } else if frequency < highCut {
                midEnergy += magnitudes[i] * magnitudes[i]
                midCount += 1
            } else {
                highEnergy += magnitudes[i] * magnitudes[i]
                highCount += 1
            }
        }
        
        let low = lowCount > 0 ? lowEnergy / Double(lowCount) : 0
        let mid = midCount > 0 ? midEnergy / Double(midCount) : 0
        let high = highCount > 0 ? highEnergy / Double(highCount) : 0
        
        return (low, mid, high)
    }
}