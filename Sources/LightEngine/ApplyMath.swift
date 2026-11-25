import Foundation

/// ApplyMode controls how a level change is applied to fixtures.
public enum ApplyMode: String, Codable, CaseIterable {
    /// Absolute mode sets all fixtures to the same value.
    case absolute
    
    /// Relative mode adds the delta to each fixture's current override value (clamped 0...1).
    case relative
}

/// ApplyMath provides functions for applying level changes with different modes.
public struct ApplyMath {
    
    /// Applies a new level value based on the apply mode.
    ///
    /// - Parameters:
    ///   - mode: The apply mode to use (absolute or relative)
    ///   - newValue: The new value to apply
    ///   - previousValue: The previous override value for this fixture
    ///   - currentValue: The current level for this fixture
    /// - Returns: The resulting value after applying the mode
    public static func apply(mode: ApplyMode, newValue: Double, previousValue: Double?, currentValue: Double) -> Double {
        switch mode {
        case .absolute:
            return newValue
            
        case .relative:
            // For relative mode, we add the delta to the current override value.
            // If there was no previous override, treat it as 0 (no change).
            let delta = newValue - currentValue
            let newOverrideValue = (previousValue ?? 0) + delta
            // Clamp the result to [0, 1]
            return max(0, min(1, newOverrideValue))
        }
    }
}