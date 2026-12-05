import Foundation

public enum OutputStatus {
    /// A warning when the show asks for network DMX but the desk is not sending it; nil when output is as configured.
    public static func warning(settings: ShowSettings, output: DMXOutput?) -> String? {
        // If settings.simulateOutput is true return nil (the operator chose simulation).
        if settings.simulateOutput {
            return nil
        }
        
        // If settings.outputProtocol == .loopback return nil.
        if settings.outputProtocol == .loopback {
            return nil
        }
        
        let plan = DeskOutput.plan(settings)
        
        // If plan is .simulated(let reason), return reason + ". Check the output host in Design > Output."
        if case let .simulated(reason) = plan {
            return reason + ". Check the output host in Design > Output."
        }
        
        // If output is a SimulatedOutput (use `as?`), return output.note + ". Showing simulated output only."
        if let simulatedOutput = output as? SimulatedOutput {
            return simulatedOutput.note + ". Showing simulated output only."
        }
        
        // If output is a GuardedOutput and its lastError is non-nil, return plan.note + " is not answering (" + lastError + "). Showing simulated output only."
        if let guardedOutput = output as? GuardedOutput,
           let lastError = guardedOutput.lastError {
            return plan.note + " is not answering (" + lastError + "). Showing simulated output only."
        }
        
        // Otherwise return nil.
        return nil
    }
}