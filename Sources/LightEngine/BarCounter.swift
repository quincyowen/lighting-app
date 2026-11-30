import Foundation

public enum BarCounter {
    /// [bar, beatInBar, phrase], all 1-based
    public static func position(beat: Int, beatsPerBar: Int, barsPerPhrase: Int) -> [Int] {
        if beat < 0 {
            return [0, 0, 0]
        }
        
        let bpb = max(beatsPerBar, 1)
        let bpp = max(barsPerPhrase, 1)
        
        let bar = beat / bpb + 1
        let beatInBar = beat % bpb + 1
        let phrase = (bar - 1) / bpp + 1
        
        return [bar, beatInBar, phrase]
    }
    
    public static func text(beat: Int, beatsPerBar: Int, barsPerPhrase: Int) -> String {
        if beat < 0 {
            return "--"
        }
        
        let bpb = max(beatsPerBar, 1)
        let bpp = max(barsPerPhrase, 1)
        
        let bar = beat / bpb + 1
        let beatInBar = beat % bpb + 1
        let phrase = (bar - 1) / bpp + 1
        
        return "Bar \(bar) · \(beatInBar)/\(bpb)"
    }
    
    public static func isPhraseStart(beat: Int, beatsPerBar: Int, barsPerPhrase: Int) -> Bool {
        if beat < 0 {
            return false
        }
        
        let bpb = max(beatsPerBar, 1)
        let bpp = max(barsPerPhrase, 1)
        
        return beat % (bpb * bpp) == 0
    }
}