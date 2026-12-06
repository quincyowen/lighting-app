import Foundation

public struct BarBeat: Equatable {
    public var bar: Int
    public var beat: Int
    public var fraction: Double
    public init(bar: Int, beat: Int, fraction: Double) {
        self.bar = bar
        self.beat = beat
        self.fraction = fraction
    }
}

public enum BarBeatPhase {
    public static func at(seconds: Double, bpm: Double, beatsPerBar: Int) -> BarBeat {
        guard bpm > 0, seconds >= 0, beatsPerBar > 0, !isNaN(bpm), !isNaN(seconds), !isNaN(Double(beatsPerBar)) else {
            return BarBeat(bar: 0, beat: 0, fraction: 0)
        }
        
        let beats = seconds * bpm / 60
        let whole = Int(beats.rounded(.down))
        let bar = whole / beatsPerBar
        let beat = whole % beatsPerBar
        let fraction = beats - Double(whole)
        
        return BarBeat(bar: bar, beat: beat, fraction: fraction)
    }
    
    public static func label(_ position: BarBeat) -> String {
        return "\(position.bar + 1).\(position.beat + 1)"
    }
}
