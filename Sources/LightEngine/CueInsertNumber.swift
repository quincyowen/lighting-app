import Foundation

public enum CueInsertNumber {
    public static func number(after previous: Double, before next: Double?) -> Double? {
        // If next is given and next <= previous, return nil
        if let next = next, next <= previous {
            return nil
        }
        
        // Define the steps to try in order
        let steps = [1, 0.5, 0.1, 0.05, 0.01, 0.005, 0.001]
        
        for step in steps {
            // Calculate k: k = floor(previous / step + 1e-9) + 1
            let k = Int(floor(previous / step + 1e-9)) + 1
            
            // Calculate c: c = ((k * step) * 1000).rounded() / 1000
            let c = ((Double(k) * step) * 1000).rounded() / 1000
            
            // If no next is given, return c for the first step (1)
            if next == nil {
                return c
            }
            
            // Otherwise, return the first c with c < next
            if c < next! {
                return c
            }
        }
        
        // No step fits → nil
        return nil
    }
}