import Foundation

public enum Timecode {
    public static func frames(hours: Int, minutes: Int, seconds: Int, frames: Int, fps: Int) -> Int {
        return ((hours * 60 + minutes) * 60 + seconds) * fps + frames
    }
    
    public static func parse(_ text: String, fps: Int) -> Int? {
        guard fps > 0 else { return nil }
        
        let parts = text.split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count == 4,
              let h = Int(parts[0]),
              let m = Int(parts[1]),
              let s = Int(parts[2]),
              let f = Int(parts[3]),
              h >= 0, m >= 0, s >= 0, f >= 0,
              m < 60,
              s < 60,
              f < fps
        else {
            return nil
        }
        
        return frames(hours: h, minutes: m, seconds: s, frames: f, fps: fps)
    }
    
    public static func format(_ totalFrames: Int, fps: Int) -> String {
        let t = max(0, totalFrames)
        let f = t % fps
        let s = (t / fps) % 60
        let m = (t / (fps * 60)) % 60
        let h = t / (fps * 3600)
        
        return String(format: "%02d:%02d:%02d:%02d", h, m, s, f)
    }
    
    public static func seconds(_ totalFrames: Int, fps: Int) -> Double {
        return Double(totalFrames) / Double(fps)
    }
}