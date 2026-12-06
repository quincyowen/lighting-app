import Foundation

public enum ScreenToNDC {
    public static func ndc(x: Double, y: Double, width: Double, height: Double) -> [Double]? {
        guard width > 0 && height > 0 else {
            return nil
        }
        
        let ndcX = 2 * x / width - 1
        let ndcY = 1 - 2 * y / height
        
        return [ndcX, ndcY]
    }
}
