import Foundation

public struct MacroLine: Equatable {
    public var command: String
    /// Seconds before the next line; nil means the next line waits for Go.
    public var wait: Double?
    public init(command: String, wait: Double?) {
        self.command = command
        self.wait = wait
    }
}

public struct MacroStep: Equatable {
    public var segment: Int
    public var time: Double
    public var command: String
    public init(segment: Int, time: Double, command: String) {
        self.segment = segment
        self.time = time
        self.command = command
    }
}

public enum MacroSchedule {
    public static func plan(_ lines: [MacroLine]) -> [MacroStep] {
        var steps: [MacroStep] = []
        var segment = 0
        var time = 0.0
        
        for line in lines {
            // Skip lines with empty commands or comments
            let trimmedCommand = line.command.trimmingCharacters(in: .whitespaces)
            if trimmedCommand.isEmpty || trimmedCommand.hasPrefix("//") {
                continue
            }
            
            // Add the step
            steps.append(MacroStep(segment: segment, time: time, command: trimmedCommand))
            
            // Update time or segment based on wait value
            if line.wait == nil {
                // Wait for Go - start new segment
                segment += 1
                time = 0
            } else {
                // Accumulate wait time (negative values treated as 0)
                time += max(0, line.wait!)
            }
        }
        
        return steps
    }
}