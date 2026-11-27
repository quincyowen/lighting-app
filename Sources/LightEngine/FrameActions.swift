import Foundation

public enum FrameActions {
    public static func activeIn(frame: String, frameOf: [String: String], active: Set<String>) -> [String] {
        return active
            .filter { frameOf[$0] == frame }
            .sorted()
    }
    
    public static func deactivateAll(inFrame frame: String, frameOf: [String: String], active: Set<String>) -> Set<String> {
        let cuesInFrame = Set(activeIn(frame: frame, frameOf: frameOf, active: active))
        return active.subtracting(cuesInFrame)
    }
}