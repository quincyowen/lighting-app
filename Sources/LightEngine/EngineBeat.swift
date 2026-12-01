import Foundation

extension Engine {
    /// Beats since engine time `start` at the current tap tempo.
    public func beatsElapsed(since start: Double) -> Double {
        let seconds = max(0, time - start)
        return seconds * tapBPM / 60
    }
    
    /// [beat in bar (1-based), bar (1-based)].
    public func beatPosition(since start: Double, beatsPerBar: Int) -> [Int] {
        return BeatIndicator.position(beats: beatsElapsed(since: start), beatsPerBar: beatsPerBar)
    }
    
    /// true during the first `width` of each beat (0...1 of a beat).
    public func beatFlash(since start: Double, width: Double) -> Bool {
        return BeatIndicator.flash(beats: beatsElapsed(since: start), width: width)
    }
}
