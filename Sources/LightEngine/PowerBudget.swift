import Foundation

public enum PowerBudget {
    public struct Load {
        public var circuit: String
        public var watts: Double
        public var count: Int
        public init(circuit: String, watts: Double, count: Int = 1) {
            self.circuit = circuit
            self.watts = watts
            self.count = count
        }
    }
    public struct Circuit: Equatable {
        public var name: String
        public var watts: Double
        public var amps: Double
        public var percent: Double
        public var over: Bool
        public init(name: String, watts: Double, amps: Double, percent: Double, over: Bool) {
            self.name = name
            self.watts = watts
            self.amps = amps
            self.percent = percent
            self.over = over
        }
    }
    public static func circuits(_ loads: [Load], volts: Double = 120, breakerAmps: Double = 20, continuousLimit: Double = 0.8) -> [Circuit] {
        // If volts or breakerAmps are invalid, return empty array
        guard volts > 0 && breakerAmps > 0 else {
            return []
        }
        
        // Group loads by circuit name (trimmed)
        var circuitLoads: [String: [Load]] = [:]
        for load in loads {
            let trimmedCircuit = load.circuit.trimmingCharacters(in: .whitespaces)
            let key = trimmedCircuit.isEmpty ? "Unassigned" : trimmedCircuit
            if circuitLoads[key] == nil {
                circuitLoads[key] = []
            }
            circuitLoads[key]?.append(load)
        }
        
        // Calculate circuits
        var circuits: [Circuit] = []
        for (name, loads) in circuitLoads.sorted(by: { $0.key < $1.key }) {
            let watts = loads.reduce(0) { total, load in
                total + max(0, load.watts * Double(load.count))
            }
            let amps = watts / volts
            let percent = (amps / breakerAmps) * 100
            let over = amps > breakerAmps * continuousLimit
            
            circuits.append(Circuit(name: name, watts: watts, amps: amps, percent: percent, over: over))
        }
        
        return circuits
    }
    
    public static func warnings(_ circuits: [Circuit]) -> [String] {
        var warnings: [String] = []
        for circuit in circuits {
            if circuit.over {
                warnings.append("\(circuit.name): \(Int(circuit.amps.rounded())) A is over the continuous limit")
            }
        }
        return warnings
    }
}