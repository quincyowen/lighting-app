import Foundation

extension Engine {
    /// One CC per physical fader of the current bank: [status, controller, value].
    public func midiBankFaderFeedback(channel: Int, firstController: Int, size: Int = 8) -> [[UInt8]] {
        guard size > 0 else { return [] }
        
        let ids = pagePlaybackIDs()
        var feedback: [[UInt8]] = []
        
        for f in 0..<size {
            let c = firstController + f
            if c > 127 {
                break
            }
            
            if let i = FaderBank.playbackIndex(fader: f, bank: faderBank, size: size, total: ids.count) {
                if let playback = stream.latest?.playbacks.first(where: { $0.id == ids[i] }) {
                    feedback.append(MIDIFeedback.cc(channel: channel, controller: c, value: playback.fader))
                } else {
                    feedback.append(MIDIFeedback.cc(channel: channel, controller: c, value: 0))
                }
            } else {
                feedback.append(MIDIFeedback.cc(channel: channel, controller: c, value: 0))
            }
        }
        
        return feedback
    }
}
