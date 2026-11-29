import Foundation

public struct OnsetDetector {
    private var history: Int
    private var sensitivity: Double
    private var minInterval: Double
    private var floor: Double
    private var energies: [Double] = []
    private var lastOnset: Double = -1000
    
    public init(history: Int = 43, sensitivity: Double = 1.5, minInterval: Double = 0.1, floor: Double = 0.01) {
        self.history = max(1, history)
        self.sensitivity = sensitivity
        self.minInterval = minInterval
        self.floor = floor
    }
    
    /// Feed the energy of one audio block; true when it is an onset.
    public mutating func feed(energy: Double, time: Double) -> Bool {
        // Keep the last H = max(1, history) energies (not including the current block)
        if energies.count < history {
            energies.append(energy)
            return false
        }
        
        // Calculate average of stored energies
        let avg = energies.reduce(0, +) / Double(energies.count)
        
        // Check if this is an onset
        let isOnset = energy > avg * sensitivity && energy > floor && (lastOnset < 0 || time - lastOnset >= minInterval)
        
        // Update energies, dropping the oldest and adding the current one
        energies.removeFirst()
        energies.append(energy)
        
        // Update last onset time if this was an onset
        if isOnset {
            lastOnset = time
        }
        
        return isOnset
    }
}