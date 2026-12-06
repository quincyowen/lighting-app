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
        guard seconds.isFinite, bpm.isFinite, bpm > 0, seconds >= 0, beatsPerBar >= 1 else {
            return BarBeat(bar: 0, beat: 0, fraction: 0)
        }
        let beats = seconds * bpm / 60
        let whole = Int(beats.rounded(.down))
        return BarBeat(bar: whole / beatsPerBar, beat: whole % beatsPerBar, fraction: beats - Double(whole))
    }

    public static func label(_ position: BarBeat) -> String {
        "\(position.bar + 1).\(position.beat + 1)"
    }
}
