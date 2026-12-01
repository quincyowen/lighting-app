<<<<<<< SEARCH
=======
import Foundation

extension Engine {
    /// One note message per playback of the current page.
    public func midiPageFeedback(channel: Int, firstNote: Int) -> [[UInt8]] {
        var out: [[UInt8]] = []
        guard let currentPage = currentPage else { return out }
        
        let page = show.pages.first { $0.id == currentPage }
        guard let ids = page?.playbackIDs else { return out }
        
        let snaps = stream.latest?.playbacks ?? []
        
        for i in 0..<ids.count {
            let n = firstNote + i
            if n > 127 {
                break
            }
            
            if let snap = snaps.first(where: { $0.id == ids[i] }) {
                let on = snap.active && !snap.releasing
                out.append(MIDIFeedback.note(channel: channel, note: n, on: on))
            }
        }
        
        return out
    }
    
    /// One CC message per playback of the current page with its fader level.
    public func midiFaderFeedback(channel: Int, firstController: Int) -> [[UInt8]] {
        var out: [[UInt8]] = []
        guard let currentPage = currentPage else { return out }
        
        let page = show.pages.first { $0.id == currentPage }
        guard let ids = page?.playbackIDs else { return out }
        
        let snaps = stream.latest?.playbacks ?? []
        
        for i in 0..<ids.count {
            let c = firstController + i
            if c > 127 {
                break
            }
            
            if let snap = snaps.first(where: { $0.id == ids[i] }) {
                let value = snap.fader
                out.append(MIDIFeedback.cc(channel: channel, controller: c, value: value))
            } else {
                out.append(MIDIFeedback.cc(channel: channel, controller: c, value: 0))
            }
        }
        
        return out
    }
}
>>>>>>> REPLACE
