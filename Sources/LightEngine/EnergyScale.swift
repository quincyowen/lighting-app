import Foundation

public struct EnergyLevels: Equatable {
    public var intensity: Double
    public var effectSpeedHz: Double
    public var movementSize: Double
    public var goboSpin: Double
}

public enum EnergyScale {
    /// A 0...1 fraction. 0 through 1 are already a fraction. A number above 1 is a song-energy mark from 2 to 10 (8 is a chorus) and is divided by 10. 1 and 10 are both full.
    public static func unit(_ raw: Double) -> Double {
        if raw > 1 { return min(raw, 10) / 10 }
        return max(raw, 0)
    }

    public static func levels(_ energy: Double) -> EnergyLevels {
        let e = min(max(energy, 0), 1)
        let intensity = 0.35 + 0.65 * e
        let effectSpeedHz = 0.05 + 0.45 * e
        let movementSize = 0.1 + 0.5 * e
        let goboSpin = 0.05 + 0.25 * e
        
        return EnergyLevels(
            intensity: intensity,
            effectSpeedHz: effectSpeedHz,
            movementSize: movementSize,
            goboSpin: goboSpin
        )
    }
    
    public static func scale(_ effect: CueEffect, energy: Double) -> CueEffect {
        var newEffect = effect
        let levels = EnergyScale.levels(energy)
        newEffect.speedHz = levels.effectSpeedHz
        
        // For movement kinds, also scale the size
        switch effect.kind {
        case .moveCircle, .moveFigure8, .movePanSweep, .moveTiltSweep, .moveBallyhoo:
            newEffect.size = levels.movementSize
        default:
            break
        }
        
        return newEffect
    }
}

extension Engine {
    @discardableResult public func applyEnergy(_ energy: Double, targets: [String]) -> [String] {
        let l = EnergyScale.levels(energy)
        var touched = [String]()
        
        for f in resolveTargets(targets) {
            // Try to set dimmer
            let touchedDimmer = trySetProgrammer(fixture: f, attribute: "dimmer", value: l.intensity)
            
            // Find gobo spin channel
            var spinChannel: String?
            let channels = channels(of: f)
            for channel in channels {
                if channel.kind == .gobo {
                    let attr = channel.attribute.lowercased()
                    if attr.contains("rot") || attr.contains("spin") {
                        spinChannel = channel.attribute
                        break
                    }
                }
            }
            
            // Try to set gobo spin if found
            var touchedSpin = false
            if let spinAttr = spinChannel {
                touchedSpin = trySetProgrammer(fixture: f, attribute: spinAttr, value: l.goboSpin)
            }
            
            // If either dimmer or spin was touched, add fixture to touched list
            if touchedDimmer || touchedSpin {
                touched.append(f)
            }
        }
        
        if !touched.isEmpty {
            setProgrammerEnabled(true)
        }
        
        return touched
    }
}