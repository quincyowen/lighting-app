import Foundation

public enum NDCToScreen {
    public static func screen(nx: Double, ny: Double, width: Double, height: Double) -> [Double]? {
        guard width > 0 && height > 0 else {
            return nil
        }
        
        let x = (nx + 1) / 2 * width
        let y = (1 - ny) / 2 * height
        
        return [x, y]
    }
}
