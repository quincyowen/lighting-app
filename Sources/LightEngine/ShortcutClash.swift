import Foundation

public struct ChordClash: Equatable {
    public var chord: String
    public var actions: [String]
    public init(chord: String, actions: [String])
    {
        self.chord = chord
        self.actions = actions
    }
}

public enum ShortcutClash {
    public static func normalize(_ chord: String) -> String? {
        guard !chord.isEmpty else {
            return nil
        }
        
        let components = chord.components(separatedBy: "+").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        
        guard !components.isEmpty else {
            return nil
        }
        
        let modifierAliases: [String: String] = [
            "command": "cmd",
            "cmd": "cmd",
            "option": "opt",
            "opt": "opt",
            "alt": "opt",
            "control": "ctrl",
            "ctrl": "ctrl",
            "shift": "shift"
        ]
        
        let modifiers = ["ctrl", "opt", "shift", "cmd"]
        var modifierSet = Set<String>()
        var key: String?
        
        for component in components {
            if let normalizedModifier = modifierAliases[component.lowercased()] {
                if !modifiers.contains(normalizedModifier) {
                    return nil
                }
                modifierSet.insert(normalizedModifier)
            } else {
                if key != nil {
                    return nil // Multiple keys
                }
                key = component.lowercased()
            }
        }
        
        // Sort and deduplicate modifiers in fixed order
        let sortedModifiers = modifierSet.sorted { mod1, mod2 in
            guard let index1 = modifiers.firstIndex(of: mod1),
                  let index2 = modifiers.firstIndex(of: mod2) else {
                return false
            }
            return index1 < index2
        }
        
        let result = (sortedModifiers + [key ?? ""]).joined(separator: "+")
        return result
    }
    
    public static func clashes(_ bindings: [(action: String, chord: String)]) -> [ChordClash] {
        var normalizedBindings: [(action: String, normalizedChord: String)] = []
        
        for binding in bindings {
            if let normalizedChord = normalize(binding.chord) {
                normalizedBindings.append((binding.action, normalizedChord))
            }
        }
        
        // Group by normalized chord
        var chordGroups: [String: [String]] = [:]
        for (action, chord) in normalizedBindings {
            if chordGroups[chord] == nil {
                chordGroups[chord] = []
            }
            if !chordGroups[chord]!.contains(action) {
                chordGroups[chord]!.append(action)
            }
        }
        
        // Filter groups with 2 or more distinct actions
        var result: [ChordClash] = []
        for (chord, actions) in chordGroups {
            if actions.count >= 2 {
                result.append(ChordClash(chord: chord, actions: actions))
            }
        }
        
        // Sort by chord ascending
        result.sort { $0.chord < $1.chord }
        
        return result
    }
}