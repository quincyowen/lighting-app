import Foundation

extension Engine {
    private func feedbackPageIDs() -> [String] {
        guard let id = currentPage else { return [] }
        for page in show.pages where page.id == id { return page.playbackIDs }
        return []
    }

    private func feedbackSnapshot(_ id: String) -> PlaybackSnapshot? {
        for s in stream.latest?.playbacks ?? [] where s.id == id { return s }
        return nil
    }

    public func midiPageFeedback(channel: Int, firstNote: Int) -> [[UInt8]] {
        let ids = feedbackPageIDs()
        var out: [[UInt8]] = []
        for i in 0..<ids.count {
            let n = firstNote + i
            if n > 127 { break }
            var on = false
            if let s = feedbackSnapshot(ids[i]) { on = s.active && !s.releasing }
            out.append(MIDIFeedback.note(channel: channel, note: n, on: on))
        }
        return out
    }

    public func midiFaderFeedback(channel: Int, firstController: Int) -> [[UInt8]] {
        let ids = feedbackPageIDs()
        var out: [[UInt8]] = []
        for i in 0..<ids.count {
            let c = firstController + i
            if c > 127 { break }
            let value = feedbackSnapshot(ids[i])?.fader ?? 0
            out.append(MIDIFeedback.cc(channel: channel, controller: c, value: value))
        }
        return out
    }
}
