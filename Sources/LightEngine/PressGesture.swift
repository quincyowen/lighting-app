import Foundation

public enum PressKind: String, Equatable {
    case tap, doubleTap, longPress
}

public enum PressGesture {
    public static func classify(presses: [(down: Double, up: Double)], longPress: Double, doubleGap: Double) -> [PressKind] {
        var result: [PressKind] = []
        var i = 0
        
        while i < presses.count {
            let current = presses[i]
            let held = current.up - current.down
            
            if held >= longPress {
                result.append(.longPress)
                i += 1
            } else if i + 1 < presses.count {
                let next = presses[i + 1]
                if (next.up - next.down) < longPress && (next.down - current.up) <= doubleGap {
                    result.append(.doubleTap)
                    i += 2
                } else {
                    result.append(.tap)
                    i += 1
                }
            } else {
                result.append(.tap)
                i += 1
            }
        }
        
        return result
    }
}