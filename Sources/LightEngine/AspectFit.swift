import Foundation

public enum AspectFit {
    public enum Mode: String, CaseIterable { case fit, fill, stretch }
    /// Part of the source that is used, normalised [x, y, w, h].
    public static func sourceRect(sourceWidth: Double, sourceHeight: Double, destWidth: Double, destHeight: Double, mode: Mode) -> [Double] {
        if sourceWidth <= 0 || sourceHeight <= 0 || destWidth <= 0 || destHeight <= 0 {
            return [0, 0, 1, 1]
        }
        
        let sa = sourceWidth / sourceHeight
        let da = destWidth / destHeight
        
        switch mode {
        case .stretch:
            return [0, 0, 1, 1]
        case .fill:
            if sa > da {
                let w = da / sa
                return [(1 - w) / 2, 0, w, 1]
            } else {
                let h = sa / da
                return [0, (1 - h) / 2, 1, h]
            }
        case .fit:
            return [0, 0, 1, 1]
        }
    }
    
    /// Where the used part lands in the destination, normalised [x, y, w, h].
    public static func destRect(sourceWidth: Double, sourceHeight: Double, destWidth: Double, destHeight: Double, mode: Mode) -> [Double] {
        if sourceWidth <= 0 || sourceHeight <= 0 || destWidth <= 0 || destHeight <= 0 {
            return [0, 0, 1, 1]
        }
        
        let sa = sourceWidth / sourceHeight
        let da = destWidth / destHeight
        
        switch mode {
        case .stretch:
            return [0, 0, 1, 1]
        case .fill:
            return [0, 0, 1, 1]
        case .fit:
            if sa > da {
                let h = da / sa
                return [0, (1 - h) / 2, 1, h]
            } else {
                let w = sa / da
                return [(1 - w) / 2, 0, w, 1]
            }
        }
    }
}