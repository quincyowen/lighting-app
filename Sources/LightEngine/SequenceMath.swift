import Foundation

public struct SequencePosition: Equatable {
    public var step: Int        // index of the step that is fading in or holding
    public var previous: Int?   // step we are crossfading FROM; nil when there is nothing to fade from
    public var mix: Double      // 0 = all previous, 1 = all `step`
    public var finished: Bool
    public init(step: Int, previous: Int?, mix: Double, finished: Bool) {
        self.step = step
        self.previous = previous
        self.mix = mix
        self.finished = finished
    }
}

public enum SequenceMath {
    public static func cycleLength(_ sequence: Sequence) -> Double {
        return sequence.steps.reduce(0) { total, step in
            total + max(0, step.fade) + max(0, step.hold)
        }
    }
    
    public static func position(of sequence: Sequence, elapsed: Double) -> SequencePosition {
        // Handle edge cases
        if sequence.steps.isEmpty {
            return SequencePosition(step: 0, previous: nil, mix: 1, finished: true)
        }
        
        let cycle = cycleLength(sequence)
        if cycle <= 0 {
            return SequencePosition(step: 0, previous: nil, mix: 1, finished: false)
        }
        
        let e = max(0, elapsed)
        let pass = Int(floor(e / cycle))
        
        // Check if we've exceeded repeat count
        if let repeatCount = sequence.repeatCount, pass >= repeatCount {
            let lastIndex = sequence.steps.count - 1
            return SequencePosition(step: lastIndex, previous: nil, mix: 1, finished: true)
        }
        
        // Calculate time within the current cycle
        let t = e - Double(pass) * cycle
        
        // Walk through steps to find where we are
        var cumulativeTime = 0.0
        for (i, step) in sequence.steps.enumerated() {
            let duration = max(0, step.fade) + max(0, step.hold)
            if t < cumulativeTime + duration {
                // We found our step
                let local = t - cumulativeTime
                
                // Determine previous step
                let previousStep = i > 0 ? i - 1 : (pass > 0 ? sequence.steps.count - 1 : nil)
                
                // Calculate mix value
                let mix: Double
                if previousStep == nil || step.fade <= 0 {
                    mix = 1.0
                } else {
                    mix = min(1, local / step.fade)
                }
                
                return SequencePosition(step: i, previous: previousStep, mix: mix, finished: false)
            }
            cumulativeTime += duration
        }
        
        // Fallback to last step if we didn't find anything (shouldn't happen with correct math)
        let lastIndex = sequence.steps.count - 1
        let previousStep = pass > 0 ? lastIndex : nil
        return SequencePosition(step: lastIndex, previous: previousStep, mix: 1, finished: false)
    }
    
    public static func blend(from: [FixtureAttribute: Double], to: [FixtureAttribute: Double], mix: Double, isFadeable: (FixtureAttribute) -> Bool) -> [FixtureAttribute: Double] {
        let m = max(0, min(1, mix)) // clamp mix to 0...1
        
        var result: [FixtureAttribute: Double] = [:]
        
        // Process keys that exist in both from and to
        for key in from.keys {
            if to[key] != nil {
                if isFadeable(key) {
                    // For fadeable properties, blend using linear interpolation
                    let fromValue = from[key]!
                    let toValue = to[key]!
                    result[key] = fromValue + (toValue - fromValue) * m
                } else {
                    // For non-fadeable properties, switch at 0.5
                    if m < 0.5 {
                        result[key] = from[key]!
                    } else {
                        result[key] = to[key]!
                    }
                }
            } else {
                // Key only in from - use from value while m < 0.5; exclude when m >= 0.5
                if m < 0.5 {
                    result[key] = from[key]!
                }
            }
        }
        
        // Add keys that exist only in to (always include these)
        for key in to.keys {
            if from[key] == nil {
                result[key] = to[key]!
            }
        }
        
        return result
    }
    
    /// Step indices in play order for one pass (0-based pass number).
    public static func stepOrder(count: Int, pass: Int, backwards: Bool, autoreverse: Bool) -> [Int] {
        if count <= 0 {
            return []
        }
        
        var base = Array(0..<count)
        if backwards {
            base = base.reversed()
        }
        
        if autoreverse && pass % 2 == 1 {
            base = base.reversed()
        }
        
        return base
    }
    
    /// Elapsed time scaled by the speed rate (negative rates count as 0 = paused).
    public static func scaledElapsed(_ elapsed: Double, speedRate: Double) -> Double {
        return elapsed * max(0, speedRate)
    }
    
    /// A copy of the sequence with its steps in reverse order (Lightkey "Reverse Presets").
    public static func reversedSteps(_ sequence: Sequence) -> Sequence {
        var newSequence = sequence
        newSequence.steps = sequence.steps.reversed()
        return newSequence
    }
}