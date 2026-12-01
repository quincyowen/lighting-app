import Foundation

extension Engine {
    /// Note message for a beat LED: on during the first `width` of each beat, velocity 127 on the downbeat and 40 on other beats.
    public func midiBeatLED(since start: Double, channel: Int, note: Int, beatsPerBar: Int = 4, width: Double = 0.25) -> [UInt8] {
        let on = self.beatFlash(since: start, width: width)
        let velocity = BeatIndicator.isDownbeat(beats: self.beatsElapsed(since: start), beatsPerBar: beatsPerBar) ? 127 : 40
        return MIDIFeedback.note(channel: channel, note: note, on: on, velocity: velocity)
    }
}
