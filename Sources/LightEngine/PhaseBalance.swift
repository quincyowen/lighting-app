import Foundation

public enum PhaseBalance {
    /// loads: fixture name → watts. Returns fixture name → phase index (0-based).
    public static func assign(_ loads: [String: Double], phases: Int) -> [String: Int] {
        // Handle edge cases
        if phases < 1 {
            return [:]
        }
        
        // Sort loads by watts descending, then name ascending
        let sortedLoads = loads.sorted { load1, load2 in
            if load1.value != load2.value {
                return load1.value > load2.value // watts descending
            }
            return load1.key < load2.key // name ascending
        }
        
        // Track the total load for each phase
        var phaseTotals = Array(repeating: 0.0, count: phases)
        var assignment = [String: Int]()
        
        // Assign each load to the phase with the smallest current total
        for (name, watts) in sortedLoads {
            // Find the phase with minimum total load
            let minPhaseIndex = phaseTotals.firstIndex(of: phaseTotals.min()!)!
            assignment[name] = minPhaseIndex
            phaseTotals[minPhaseIndex] += watts
        }
        
        return assignment
    }
    
    public static func totals(_ loads: [String: Double], assignment: [String: Int], phases: Int) -> [Double] {
        // Handle edge cases
        if phases < 1 {
            return []
        }
        
        // Initialize phase totals
        var phaseTotals = Array(repeating: 0.0, count: phases)
        
        // Add each load to its assigned phase
        for (name, watts) in loads {
            if let phaseIndex = assignment[name], phaseIndex >= 0 && phaseIndex < phases {
                phaseTotals[phaseIndex] += watts
            }
        }
        
        return phaseTotals
    }
}