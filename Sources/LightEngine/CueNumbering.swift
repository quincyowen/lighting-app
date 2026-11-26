public enum CueNumbering {
    /// Leading digits followed by ONE space are the number. "001 Intro" → (1, "Intro", width 3). Otherwise (nil, whole name, 0).
    public static func split(_ name: String) -> (number: Int?, title: String, width: Int) {
        // Find where digits end and space begins
        var i = 0
        while i < name.count {
            let char = name[name.index(name.startIndex, offsetBy: i)]
            if !char.isNumber {
                break
            }
            i += 1
        }
        
        // If we found digits followed by a space, parse them
        if i > 0 && i < name.count && name[name.index(name.startIndex, offsetBy: i)] == " " {
            let numberString = String(name[..<name.index(name.startIndex, offsetBy: i)])
            let title = String(name[name.index(name.startIndex, offsetBy: i + 1)...])
            return (Int(numberString), title, numberString.count)
        }
        
        // No valid number prefix found
        return (nil, name, 0)
    }
    
    /// Renumber 1, 2, 3 … in list order with zero-padded width (default 3), keeping each title.
    public static func renumber(_ names: [String], width: Int = 3) -> [String] {
        var result: [String] = []
        var currentNumber = 1
        
        for name in names {
            let (number, title, _) = split(name)
            
            if let number = number {
                // If the name already has a number, we'll renumber it
                let paddedNumber = String(format: "%0\(width)d", currentNumber)
                result.append("\(paddedNumber) \(title)")
                currentNumber += 1
            } else {
                // If the name doesn't have a number, we'll add one
                let paddedNumber = String(format: "%0\(width)d", currentNumber)
                result.append("\(paddedNumber) \(name)")
                currentNumber += 1
            }
        }
        
        return result
    }
    
    /// Remove the number prefix from every name.
    public static func removeNumbers(_ names: [String]) -> [String] {
        var result: [String] = []
        
        for name in names {
            let (_, title, _) = split(name)
            result.append(title)
        }
        
        return result
    }
    
    /// Name for a new cue inserted after `previous`: previous number + 1 with the same zero-padded width, then a space, then `title`. If `previous` has no number, just `title`.
    public static func nextName(after previous: String, title: String) -> String {
        let (number, _, width) = split(previous)
        
        if let number = number {
            let newNumber = number + 1
            return String(format: "%0\(width)d \(title)", newNumber)
        }
        
        return title
    }
}