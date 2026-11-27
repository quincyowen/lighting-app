import Foundation

public enum BeatIndicator {
    public static func position(beats: Double, beatsPerBar: Int) -> [Int] {
        let bpb = max(1, beatsPerBar)
        let b = Int(max(0, beats).rounded(.down))
        return [b % bpb + 1, b / bpb + 1]
    }
    
    public static func isDownbeat(beats: Double, beatsPerBar: Int) -> Bool {
        return position(beats: beats, beatsPerBar: beatsPerBar)[0] == 1
    }
    
    public static func flash(beats: Double, width: Double) -> Bool {
        let w = max(0, beats) - max(0, beats).rounded(.down)
        return w < width
    }
}