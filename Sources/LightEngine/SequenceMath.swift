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
}