import Foundation

public enum BindingAudit {
    public static func incomplete(_ bindings: [MIDIBinding]) -> [Int] {
        var result: [Int] = []
        
        for (index, binding) in bindings.enumerated() {
            // Check channel validity
            if binding.channel < 1 || binding.channel > 16 {
                result.append(index)
                continue
            }
            
            // Check action-specific requirements
            switch binding.action {
            case .go, .back, .release, .toggle, .flash, .temp:
                if binding.playbackID == nil || binding.playbackID!.isEmpty {
                    result.append(index)
                }
            case .cue:
                if binding.cueName == nil || binding.cueName!.isEmpty {
                    result.append(index)
                }
            case .page:
                if binding.livePage == nil {
                    result.append(index)
                }
            case .blackout:
                // blackout never needs anything else, so we don't add to result
                break
            }
        }
        
        return result.sorted()
    }
    
    public static func active(_ bindings: [MIDIBinding], visiblePages: Set<Int>) -> [Int] {
        var result: [Int] = []
        
        for (index, binding) in bindings.enumerated() {
            if binding.livePage == nil || visiblePages.contains(binding.livePage!) {
                result.append(index)
            }
        }
        
        return result.sorted()
    }
}